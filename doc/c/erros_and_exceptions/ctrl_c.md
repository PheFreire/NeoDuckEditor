**Detectando o Ctrl+C**

> `signal.h`

Quando você aperta `Ctrl+C` no terminal, o sistema envia o sinal `SIGINT` para o programa que está rodando, e a ação padrão desse sinal é encerrar o processo na hora, sem rodar o resto do `main`, sem chamar as funções do `atexit` e sem dar chance de salvar ou liberar nada

> Um sinal é um aviso que o sistema operacional entrega a um processo de forma assíncrona, ou seja, no meio de qualquer instrução que ele esteja executando. Cada sinal tem um número e um nome (`SIGINT`, `SIGTERM`, `SIGSEGV`) e uma ação padrão. Para a maioria deles, o programa pode trocar essa ação por uma função sua, chamada de **handler**

- O `Ctrl+C` não é um caractere que o programa lê. Quem transforma a tecla em `SIGINT` é o terminal, antes de qualquer `read` ou `scanf`
- A linguagem C não tem exceções como `try` e `catch`. Detectar o `Ctrl+C` é registrar um handler para o `SIGINT` e, dentro dele, só avisar o resto do programa que o sinal chegou

---

**Sem tratamento**

```c
#include <stdio.h>
#include <unistd.h>

int main(void)
{
    printf("rodando, aperte Ctrl+C\n");

    while (1) {
        sleep(1);
    }

    // nunca chega aqui, o SIGINT mata o processo dentro do sleep
    printf("fim\n");
    return 0;
}
```

```bash
./programa
echo $?
```

```text
rodando, aperte Ctrl+C
^C
130
```

- O `^C` é o terminal mostrando a tecla apertada, e o `fim` nunca aparece
- O status `130` é `128 + 2`, o jeito que o shell indica que o processo morreu pelo sinal número `2`, o `SIGINT`

---

**sigaction**

O `sigaction` troca a ação de um sinal pela função que você passar, e é a forma recomendada de instalar um handler

```c
#include <signal.h>

int sigaction(int sig, const struct sigaction *act, struct sigaction *oldact);
```

- `sig`: o sinal que vai ser tratado, no caso `SIGINT`
- `act`: a nova ação. O campo `sa_handler` recebe a função, o `sa_mask` diz quais sinais ficam bloqueados enquanto ela roda e o `sa_flags` muda detalhes do comportamento
- `oldact`: onde gravar a ação anterior, para poder restaurá-la depois. Pode ser `NULL`

- Devolve `0` em caso de sucesso e `-1` em caso de erro, com o motivo no `errno`
- O handler tem a forma `void handler(int sig)`, e recebe o número do sinal que o chamou. Assim a mesma função pode tratar `SIGINT` e `SIGTERM`
- Depois de instalado, o handler continua valendo para os próximos `Ctrl+C`, até você trocar a ação de novo

---

**Avisando o programa com uma flag**

O handler interrompe o programa em qualquer ponto, até no meio de um `printf` ou de um `malloc`. Por isso ele não faz o trabalho de encerrar: só liga uma flag, e o laço principal confere essa flag e sai de forma organizada

Contando segundos até o usuário apertar `Ctrl+C` e, depois disso, liberando a memória e mostrando quanto tempo rodou:

```c
#define _POSIX_C_SOURCE 200809L  // libera o sigaction com -std=c11 no Linux

#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

// volatile: o compilador relê a variável a cada volta do laço
// sig_atomic_t: leitura e escrita acontecem de uma vez, sem o sinal cortar no meio
static volatile sig_atomic_t interrompido = 0;

static void ao_sigint(int sig)
{
    (void)sig;
    interrompido = 1;  // só avisa, quem encerra é o main
}

int main(void)
{
    struct sigaction sa;
    memset(&sa, 0, sizeof(sa));
    sa.sa_handler = ao_sigint;
    sigemptyset(&sa.sa_mask);  // nenhum outro sinal bloqueado durante o handler
    sa.sa_flags = 0;           // sem SA_RESTART, o sleep é interrompido na hora

    if (sigaction(SIGINT, &sa, NULL) == -1) {
        perror("sigaction");
        return 1;
    }

    int *dados = malloc(100 * sizeof(int));
    int segundos = 0;

    printf("rodando, aperte Ctrl+C\n");

    while (!interrompido) {
        sleep(1);
        if (!interrompido) {
            segundos++;
        }
    }

    // daqui para baixo o programa roda normalmente, fora do handler
    printf("\nCtrl+C detectado depois de %d segundos\n", segundos);
    free(dados);

    return 0;
}
```

```text
rodando, aperte Ctrl+C
^C
Ctrl+C detectado depois de 3 segundos
```

- O `printf` e o `free` ficam no `main`, depois do laço, e não dentro do handler
- A flag precisa ser global, porque o handler não recebe nenhum ponteiro para os dados do programa
- Sem o `volatile`, o compilador pode ler `interrompido` uma vez só antes do laço, e com `-O2` o `while` vira um laço infinito (ver `doc/c/compilers/gcc/doc/optimization.md`)
- O `#define _POSIX_C_SOURCE` vem antes de todos os `#include`. Com `-std=c11` no Linux, sem ele o `sigaction` não é declarado

---

**Chamadas interrompidas e EINTR**

Quando o sinal chega enquanto o programa está parado em uma chamada que espera, como `sleep`, `read` ou `accept`, o handler roda e a chamada volta antes do tempo

- O `sleep` devolve quantos segundos faltavam
- O `read`, o `accept` e o `nanosleep` devolvem `-1` com `errno` igual a `EINTR`, o que não é um erro de verdade, só o aviso de que um sinal chegou
- Com `sa.sa_flags = SA_RESTART`, a maioria dessas chamadas recomeça sozinha depois do handler. Isso é ruim para detectar o `Ctrl+C`, porque um `read` esperando o teclado continuaria parado e o laço nunca conferiria a flag

Lendo linhas do teclado até o usuário apertar `Ctrl+C`, tratando o `EINTR` como o sinal para sair:

```c
#include <errno.h>

char buf[256];

while (!interrompido) {
    ssize_t n = read(STDIN_FILENO, buf, sizeof(buf));

    if (n == -1 && errno == EINTR) {
        continue;  // o Ctrl+C acordou o read, o while confere a flag e sai
    }
    if (n <= 0) {
        break;     // erro de verdade ou fim da entrada (Ctrl+D)
    }

    write(STDOUT_FILENO, buf, n);
}
```

---

**Saindo com o status de quem morreu pelo Ctrl+C**

O programa do exemplo termina com `return 0`, e para o shell parece que ele acabou normalmente. Scripts e outros programas que chamaram o seu usam o status `130` para saber que ele foi interrompido. Depois de limpar tudo, volte a ação padrão e mande o sinal para o próprio processo:

```c
// no fim do main, no lugar do return 0
free(dados);

signal(SIGINT, SIG_DFL);  // volta à ação padrão, que é encerrar
raise(SIGINT);            // o processo morre pelo SIGINT, e o shell vê 130
```

---

**Ignorando o Ctrl+C**

Para um trecho que não pode ser cortado no meio, como a gravação de um arquivo, troque a ação por `SIG_IGN` e restaure a anterior depois:

```c
struct sigaction ignorar, anterior;
memset(&ignorar, 0, sizeof(ignorar));
ignorar.sa_handler = SIG_IGN;
sigemptyset(&ignorar.sa_mask);

sigaction(SIGINT, &ignorar, &anterior);  // a partir daqui o Ctrl+C não faz nada
gravar_arquivo();
sigaction(SIGINT, &anterior, NULL);      // volta o handler que estava antes
```

- O `Ctrl+C` apertado durante o trecho ignorado é perdido, ele não fica guardado para depois

---

> Dentro de um handler só podem ser chamadas funções **async-signal-safe**, que funcionam mesmo interrompendo o programa no meio de qualquer coisa. `write`, `_exit`, `signal` e `raise` são, mas `printf`, `malloc`, `free` e `exit` não. Se o sinal chegar enquanto o `main` está dentro de um `printf`, um `printf` no handler pode corromper o buffer ou travar o programa

> O `signal` também instala handlers, mas o comportamento dele muda de sistema para sistema (em alguns a ação volta para a padrão depois do primeiro sinal). Use o `signal` só para `SIG_DFL` e `SIG_IGN`, e o `sigaction` para instalar funções

> O `SIGTERM` é o que o `kill` manda por padrão, e o `SIGHUP` chega quando a janela do terminal é fechada. Instale o mesmo handler para os três se o programa precisa limpar tudo em qualquer encerramento. O `SIGKILL` (`kill -9`) não pode ser tratado nem ignorado

> Com o terminal em raw mode e o `ISIG` desligado, o `Ctrl+C` não gera `SIGINT` e chega ao programa como o byte `3` (ver `doc/c/termios/terminal-restoration.md`)
