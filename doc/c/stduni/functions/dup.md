**dup e dup2**

> `unistd.h`

O `dup` e o `dup2` criam um novo descritor de arquivo que aponta para o mesmo arquivo, pipe ou socket de um descritor que já existe, e são a base para redirecionar a entrada e a saída de um programa

```c
#include <unistd.h>

int dup(int oldfd);
int dup2(int oldfd, int newfd);
```

- `oldfd`: o descritor que vai ser copiado
- `newfd`: o número exato que a cópia deve receber (só no `dup2`)

- O `dup` devolve a cópia no **menor** número livre
- O `dup2` devolve a cópia em `newfd`. Se `newfd` já estava aberto, ele é fechado antes, sem aviso
- Se `oldfd` e `newfd` são o mesmo número, o `dup2` não faz nada e só devolve `newfd`
- Os dois devolvem `-1` em caso de erro, com o motivo no `errno` (`EBADF` quando `oldfd` não está aberto)
- O original e a cópia dividem a mesma posição de leitura e escrita. Um `read` em um avança a posição do outro
- A marca `FD_CLOEXEC` não é copiada, então a cópia continua aberta depois de um `exec`

```c
int copia = dup(fd);           // copia recebe o menor número livre, como 4
dup2(fd, STDOUT_FILENO);       // o 1 passa a apontar para o mesmo lugar que fd
```

---

**Redirecionando a saída para um arquivo**

Colocando um arquivo no lugar do `STDOUT_FILENO`, tudo que o programa escreve na saída padrão, inclusive pelo `printf`, vai para o arquivo:

```c
#include <fcntl.h>
#include <stdio.h>
#include <unistd.h>

int main(void)
{
    int fd = open("saida.txt", O_WRONLY | O_CREAT | O_TRUNC, 0644);
    if (fd == -1) {
        perror("open");
        return 1;
    }

    printf("isso vai para o terminal\n");
    fflush(stdout);  // esvazia o que ainda era do terminal

    dup2(fd, STDOUT_FILENO);  // o 1 agora é o saida.txt
    close(fd);                // o 1 basta, o fd original não é mais necessário

    printf("isso vai para o arquivo\n");
    return 0;
}
```

```bash
./programa
cat saida.txt
```

```text
isso vai para o terminal
isso vai para o arquivo
```

- O `fflush` antes do `dup2` é necessário. Sem ele, o texto que ainda estava no buffer do `printf` iria parar no arquivo
- Depois do `dup2`, o `fd` e o `1` são duas portas para o mesmo arquivo. Fechar o `fd` não fecha o arquivo, porque o `1` continua aberto
- O shell faz exatamente isso em `./programa > saida.txt`, antes de chamar o `exec`

---

**Salvando e restaurando a saída**

Para redirecionar só por um tempo, guarde uma cópia do descritor original com `dup` e coloque ela de volta depois:

```c
fflush(stdout);
int terminal = dup(STDOUT_FILENO);  // guarda o terminal em outro número

dup2(fd, STDOUT_FILENO);
printf("vai para o arquivo\n");
fflush(stdout);

dup2(terminal, STDOUT_FILENO);      // o 1 volta a ser o terminal
close(terminal);

printf("vai para o terminal\n");
```

---

**Ligando dois programas com um pipe**

Fazendo o mesmo que o shell faz em `ls | wc -l`: um filho com a saída no lado de escrita do pipe e outro com a entrada no lado de leitura:

```c
#include <sys/wait.h>
#include <unistd.h>

int main(void)
{
    int fd[2];
    pipe(fd);

    if (fork() == 0) {
        dup2(fd[1], STDOUT_FILENO);  // a saída do ls vai para o pipe
        close(fd[0]);
        close(fd[1]);
        execlp("ls", "ls", (char *)NULL);
        _exit(127);
    }

    if (fork() == 0) {
        dup2(fd[0], STDIN_FILENO);   // a entrada do wc vem do pipe
        close(fd[0]);
        close(fd[1]);
        execlp("wc", "wc", "-l", (char *)NULL);
        _exit(127);
    }

    // o pai fecha os dois lados, ou o wc nunca recebe o fim
    close(fd[0]);
    close(fd[1]);

    wait(NULL);
    wait(NULL);
    return 0;
}
```

```text
       7
```

> Depois do `dup2`, os dois descritores originais do pipe precisam ser fechados em cada filho. Se um deles ficar aberto, o lado de escrita nunca é fechado por completo e o `wc` espera para sempre (ver `pipe.md`)

> O `dup2` faz o `close` e a cópia em um único passo. Fazer `close(1)` seguido de `dup(fd)` também funciona, por causa da regra do menor número livre, mas em um programa com threads outra thread pode abrir algo no `1` entre as duas chamadas
