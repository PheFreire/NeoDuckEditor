**pipe**

> `unistd.h`

O `pipe` cria um canal de comunicação de mão única dentro do sistema, com dois descritores: tudo que é escrito em um deles sai, na mesma ordem, quando se lê do outro

> Um pipe é um buffer mantido pelo sistema operacional, sem nenhum arquivo no disco. Ele é a base do `|` do shell: em `ls | wc -l`, a saída do `ls` é ligada ao lado de escrita de um pipe, e a entrada do `wc` ao lado de leitura

```c
#include <unistd.h>

int pipe(int fd[2]);
```

- `fd`: um vetor de dois `int` onde o `pipe` grava os descritores criados
	- `fd[0]`: o lado de **leitura**
	- `fd[1]`: o lado de **escrita**

- Devolve `0` em caso de sucesso e `-1` em caso de erro, com o motivo no `errno` (`EMFILE` quando o processo já chegou no limite de descritores abertos)
- Os bytes saem na ordem em que entraram, e cada byte só pode ser lido uma vez
- Sozinho, dentro de um único processo, o pipe não serve para muita coisa. Ele é útil junto com o `fork`, porque o filho herda os dois descritores e os dois processos passam a conversar por ele

```c
int fd[2];
pipe(fd);

write(fd[1], "oi", 2);  // entra pelo lado 1

char buf[2];
read(fd[0], buf, 2);    // sai pelo lado 0, buf fica com "oi"
```

---

**Conversando com um processo filho**

O pai escreve uma mensagem e o filho lê e mostra na tela. Cada processo fecha o lado que não usa:

```c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

int main(void)
{
    int fd[2];
    if (pipe(fd) == -1) {
        perror("pipe");
        return 1;
    }

    pid_t pid = fork();

    if (pid == 0) {
        // filho: só lê
        close(fd[1]);

        char buf[64];
        ssize_t n;

        // read devolve 0 quando o pai fecha o lado de escrita
        while ((n = read(fd[0], buf, sizeof(buf))) > 0) {
            printf("filho recebeu: %.*s\n", (int)n, buf);
        }

        close(fd[0]);
        exit(0);  // sai daqui para o filho não continuar no código do pai
    }

    // pai: só escreve
    close(fd[0]);

    const char *msg = "ola, filho";
    write(fd[1], msg, strlen(msg));

    close(fd[1]);           // avisa o filho que não vem mais nada
    waitpid(pid, NULL, 0);  // espera o filho terminar
    return 0;
}
```

```text
filho recebeu: ola, filho
```

- Depois do `fork`, os dois processos têm os dois lados abertos, por isso cada um fecha o que não usa
- O `%.*s` imprime só `n` caracteres de `buf`, já que o `read` não coloca o `\0` no final
- Para conversar nos dois sentidos são necessários dois pipes, um para cada direção

---

**Por que fechar os lados que não usa**

O `read` no lado de leitura só devolve `0` quando **todos** os descritores do lado de escrita estão fechados, em todos os processos

- Se o filho não fechar o próprio `fd[1]`, ele mesmo mantém o lado de escrita aberto, e o `read` dele espera para sempre mesmo depois do pai fechar o dele
- Se o pai não fechar o `fd[0]` e o filho terminar, o pai continua podendo escrever sem receber o `SIGPIPE`, e os dados se acumulam sem ninguém para ler

---

**O pipe cheio**

O buffer do pipe tem um tamanho limitado, em torno de 64 KiB no Linux e entre 16 KiB e 64 KiB no macOS. Quando ele enche, o `write` bloqueia até o outro lado ler alguma coisa

- Um processo que escreve muito e só lê a resposta no final pode travar com o outro, se os dois estiverem esperando ao mesmo tempo
- Escritas de até `PIPE_BUF` bytes (pelo menos 512, e 4096 no Linux) entram inteiras de uma vez. Assim, vários processos escrevendo no mesmo pipe não misturam as mensagens pequenas

> Escrever em um pipe sem nenhum leitor gera o sinal `SIGPIPE`, que encerra o processo (ver `write.md`)

> Para ligar a saída de um programa externo a um pipe, como o shell faz no `|`, o filho usa o `dup2` para colocar o lado do pipe no lugar do `STDOUT_FILENO` antes do `exec` (ver `dup.md` e `exec.md`)
