**alarm**

> `unistd.h`

O `alarm` programa o sistema para enviar o sinal `SIGALRM` ao processo depois de uma quantidade de segundos, sem pausar nada, e o programa continua rodando normalmente enquanto o tempo corre

```c
#include <unistd.h>

unsigned int alarm(unsigned int seconds);
```

- `seconds`: daqui a quantos segundos o `SIGALRM` deve chegar. Com `0` cancela o alarme pendente

- Devolve quantos segundos faltavam para o alarme anterior, ou `0` se não havia nenhum
- Nunca falha e não mexe no `errno`
- Existe só **um** alarme por processo. Chamar o `alarm` de novo substitui o anterior em vez de criar outro
- A ação padrão do `SIGALRM` é encerrar o processo. Sem um handler instalado, o programa morre quando o tempo acaba, e o shell mostra `Alarm clock`
- O alarme continua valendo depois de um `exec`, mas o filho criado com `fork` começa sem nenhum

```c
alarm(5);                       // daqui a 5 segundos chega o SIGALRM
unsigned int faltava = alarm(0);  // cancela, e faltava recebe o que restava
```

---

**Limitando o tempo de uma tarefa**

Sem handler, o alarme serve como um limite de tempo para o programa inteiro:

```c
#include <stdio.h>
#include <unistd.h>

int main(void)
{
    alarm(3);  // depois de 3 segundos o processo é encerrado

    for (int i = 1;; i++) {
        printf("trabalhando %d\n", i);
        sleep(1);
    }
}
```

```text
trabalhando 1
trabalhando 2
trabalhando 3
Alarm clock
```

> Esse exemplo usa `sleep` só para mostrar a passagem do tempo. Em um programa de verdade, evite misturar os dois, porque em alguns sistemas o `sleep` é feito com o próprio `SIGALRM` e um atrapalha o outro (ver `sleep.md`)

---

**Desistindo de esperar a entrada**

Com um handler instalado sem a flag `SA_RESTART`, o `SIGALRM` interrompe um `read` bloqueado, que devolve `-1` com `errno` igual a `EINTR`. Assim dá para desistir de esperar o usuário depois de um tempo:

```c
#include <errno.h>
#include <signal.h>
#include <stdio.h>
#include <unistd.h>

void ao_tocar(int sig)
{
    (void)sig;  // só existe para o read ser interrompido
}

int main(void)
{
    struct sigaction sa = {0};
    sa.sa_handler = ao_tocar;
    sigaction(SIGALRM, &sa, NULL);  // sem SA_RESTART

    printf("digite algo em 5 segundos: ");
    fflush(stdout);

    char buf[64];
    alarm(5);
    ssize_t n = read(STDIN_FILENO, buf, sizeof(buf));
    alarm(0);  // chegou a tempo, cancela o alarme

    if (n == -1 && errno == EINTR) {
        printf("\ntempo esgotado\n");
        return 1;
    }

    printf("você digitou %zd bytes\n", n);
    return 0;
}
```

```text
digite algo em 5 segundos:
tempo esgotado
```

- O `alarm(0)` logo depois do `read` evita que o sinal chegue mais tarde, no meio de outra parte do programa
- O handler pode ficar vazio. O que interessa é que, com um handler instalado, o sinal não encerra o processo e o `read` volta

> Com a flag `SA_RESTART`, o sistema faria o `read` voltar a esperar sozinho depois do handler, e o tempo limite não teria efeito nenhum

> O `alarm` só trabalha com segundos inteiros e só tem um alarme por processo. Para intervalos menores ou para vários temporizadores, use o `setitimer`, da `sys/time.h`, ou o `timer_create`, da `time.h`
