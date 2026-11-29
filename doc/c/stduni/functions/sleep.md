**sleep**

> `unistd.h`

O `sleep` pausa a thread que o chamou por uma quantidade de segundos inteiros, e durante essa espera o sistema operacional não executa o programa, liberando o processador para os outros processos

> Dormir não é o mesmo que esperar em um laço vazio. Um laço que fica conferindo o relógio ("busy wait") mantém o processador ocupado em 100% sem fazer nada útil. Com o `sleep`, o sistema tira a thread da fila de execução e só a coloca de volta quando o tempo acaba ou quando chega um sinal

```c
#include <unistd.h>

unsigned int sleep(unsigned int seconds);
```

- `seconds`: quanto tempo esperar, em segundos inteiros. Com `0` a função volta na hora

- Devolve `0` quando dormiu o tempo todo
- Devolve quantos segundos ainda faltavam quando um sinal tratado por um handler acorda a thread antes da hora
- Nunca falha e não mexe no `errno`
- O tempo real de espera pode passar um pouco do pedido, porque depois de acordar a thread ainda precisa esperar a vez de rodar
- Pausa só a thread que chamou. As outras threads do processo continuam rodando normalmente

```c
printf("esperando...\n");
sleep(2);
printf("pronto\n");  // aparece 2 segundos depois
```

---

**O texto que não aparece antes do sleep**

O `printf` não escreve direto no terminal. Ele guarda o texto em um buffer, e quando a saída é um terminal esse buffer só é esvaziado ao encontrar um `\n`. Um texto sem `\n` antes do `sleep` fica preso e só aparece depois:

```c
printf("carregando");
sleep(3);             // a tela fica vazia durante os 3 segundos
printf(" pronto\n");  // as duas partes aparecem juntas aqui
```

Mostrando uma barra de pontos, um a cada segundo, esvaziando o buffer com `fflush` antes de cada espera:

```c
#include <stdio.h>
#include <unistd.h>

int main(void)
{
    printf("carregando");
    fflush(stdout);  // manda o texto para o terminal agora

    for (int i = 0; i < 3; i++) {
        sleep(1);
        printf(".");
        fflush(stdout);
    }

    printf(" pronto\n");
    return 0;
}
```

```text
carregando... pronto
```

> O `fflush(stdout)` só é necessário quando o texto não termina em `\n`. Se a saída for redirecionada para um arquivo ou pipe, o buffer passa a ser esvaziado só quando enche, e até as linhas com `\n` ficam presas (ver `write.md`)

---

**Acordado antes da hora por um sinal**

Quando um sinal chega e o programa tem um handler instalado para ele, o handler roda e o `sleep` volta logo em seguida, devolvendo quantos segundos faltavam. Ele nunca volta a dormir sozinho, nem com a flag `SA_RESTART` no `sigaction`

- Se o sinal não tem handler e a ação padrão é encerrar, como o `SIGINT` do `Ctrl+C`, o processo morre dentro do `sleep` e a função nunca volta
- Se o sinal está sendo ignorado, o `sleep` continua dormindo como se nada tivesse acontecido

Garantindo a espera completa mesmo com sinais chegando no meio:

```c
unsigned int restante = 10;

while (restante > 0) {
    restante = sleep(restante);  // se for acordado, volta a dormir só o que faltou
}
```

Fazendo o contrário, usando o retorno para sair da espera assim que o usuário aperta `Ctrl+C`:

```c
#include <signal.h>
#include <stdio.h>
#include <unistd.h>

volatile sig_atomic_t parar = 0;

void ao_receber_sigint(int sig)
{
    (void)sig;
    parar = 1;  // só avisa, quem encerra é o main
}

int main(void)
{
    struct sigaction sa = {0};
    sa.sa_handler = ao_receber_sigint;
    sigaction(SIGINT, &sa, NULL);

    unsigned int faltou = sleep(30);

    if (parar) {
        printf("interrompido, faltavam %u segundos\n", faltou);
    } else {
        printf("dormiu os 30 segundos\n");
    }

    return 0;
}
```

```text
^Cinterrompido, faltavam 27 segundos
```

> Como montar o handler e por que ele só liga uma flag está em `doc/c/erros_and_exceptions/ctrl_c.md`

---

**Repetindo uma tarefa periodicamente**

```c
for (;;) {
    verificar_atualizacoes();
    sleep(60);  // espera um minuto depois de cada verificação
}
```

> Esse laço não roda exatamente a cada 60 segundos. Ele espera 60 segundos depois do fim de cada tarefa, então o tempo da própria tarefa vai se somando. Para um intervalo exato, calcule o próximo horário com `clock_gettime` e durma só a diferença (ver `doc/c/time/current/clock_gettime.md`)

---

**Esperando menos de um segundo**

O parâmetro é um `unsigned int`, então `sleep(0.5)` converte o `0.5` para `0` e não espera nada. O compilador só avisa com `-Wconversion` ou `-Wfloat-conversion`. Para frações de segundo, use o `nanosleep`, da `time.h`:

```c
#include <time.h>

struct timespec meio = {0, 500000000};  // 0 segundos e 500 milhões de nanossegundos
nanosleep(&meio, NULL);                 // 0.5 s
```

> O antigo `usleep`, em microssegundos, ainda existe no Linux e no macOS, mas foi removido do POSIX em 2008. Com `-std=c11` no Linux ele nem aparece na `unistd.h` sem definir `_DEFAULT_SOURCE`. Prefira o `nanosleep` em código novo (ver `doc/c/time/sleep/nanosleep.md`)

> Não misture `sleep` com `alarm` no mesmo programa. Em alguns sistemas o `sleep` é feito com o próprio `SIGALRM`, e um pode cancelar ou atrapalhar o outro (ver `alarm.md`)

> O `sleep` é do POSIX e não existe no Windows. O equivalente lá é o `Sleep(milissegundos)`, da `windows.h`, com `S` maiúsculo e em milissegundos
