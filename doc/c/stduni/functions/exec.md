**exec**

> `unistd.h`

A família `exec` troca o programa que o processo está rodando por outro, carregando o novo executável na mesma memória e começando pelo `main` dele, sem criar um processo novo

> O processo continua o mesmo, com o mesmo PID e os mesmos descritores abertos. O que muda é o código, as variáveis, o heap e a pilha, que são todos descartados e substituídos pelos do novo programa. Por isso nada do que vem depois de um `exec` que deu certo chega a rodar

```c
#include <unistd.h>

int execl(const char *path, const char *arg, ... /* (char *)NULL */);
int execlp(const char *file, const char *arg, ... /* (char *)NULL */);
int execle(const char *path, const char *arg, ... /* (char *)NULL, char *const envp[] */);
int execv(const char *path, char *const argv[]);
int execvp(const char *file, char *const argv[]);
int execve(const char *path, char *const argv[], char *const envp[]);
```

- `path`: o caminho do executável, como `/bin/ls`
- `file`: só o nome do programa, como `ls`, procurado nos diretórios do `PATH`
- `arg`, `argv`: os argumentos do novo programa, o que ele recebe no próprio `argv`. Terminam sempre com `NULL`
- `envp`: as variáveis de ambiente do novo programa, também terminadas com `NULL`

- Só volta em caso de erro, devolvendo `-1` com o motivo no `errno` (`ENOENT` quando o programa não existe, `EACCES` quando não tem permissão de execução)
- Os descritores abertos continuam abertos no novo programa, a não ser os marcados com `FD_CLOEXEC` (ou abertos com `O_CLOEXEC`)
- Os sinais com handler voltam para a ação padrão, já que a função do handler não existe mais. Os sinais ignorados continuam ignorados

---

**As letras do nome**

| Letra | Significa | Funções |
|-------|-----------|---------|
| `l` | os argumentos vêm em lista, um por parâmetro | `execl`, `execlp`, `execle` |
| `v` | os argumentos vêm em um vetor | `execv`, `execvp`, `execve` |
| `p` | procura o programa no `PATH` | `execlp`, `execvp` |
| `e` | recebe as variáveis de ambiente | `execle`, `execve` |

- Sem o `e`, o novo programa herda as variáveis de ambiente do processo atual
- Sem o `p`, o programa precisa ser passado com o caminho, absoluto ou relativo ao diretório atual
- O `execve` é a chamada do sistema de verdade, e todas as outras são montadas em cima dele

```c
execl("/bin/ls", "ls", "-l", "/tmp", (char *)NULL);

execlp("ls", "ls", "-l", "/tmp", (char *)NULL);  // acha o ls no PATH

char *args[] = {"ls", "-l", "/tmp", NULL};
execvp("ls", args);                              // mesma coisa com um vetor
```

> O primeiro argumento depois do programa é o `argv[0]` do novo programa, que por convenção é o próprio nome dele. Por isso o `"ls"` aparece duas vezes. Esquecer ele faz o `-l` virar o `argv[0]` e sumir dos argumentos

> Nas funções com `l`, o `NULL` do final precisa do cast `(char *)NULL`. Como são funções variádicas, um `NULL` definido como `0` seria passado como `int`, que pode ter um tamanho diferente de um ponteiro (ver `doc/c/args/type-promotion.md`)

---

**fork, exec e waitpid**

Para rodar outro programa e continuar o seu, primeiro crie um filho com `fork` e troque o programa só dele com `exec`. É o que o shell faz a cada comando:

```c
#include <stdio.h>
#include <sys/wait.h>
#include <unistd.h>

int main(void)
{
    pid_t pid = fork();

    if (pid == -1) {
        perror("fork");
        return 1;
    }

    if (pid == 0) {
        char *args[] = {"ls", "-l", "/tmp", NULL};
        execvp("ls", args);

        // só chega aqui se o exec falhou
        perror("execvp");
        _exit(127);
    }

    int status;
    waitpid(pid, &status, 0);

    if (WIFEXITED(status)) {
        printf("ls terminou com %d\n", WEXITSTATUS(status));
    }

    return 0;
}
```

```text
total 0
drwx------  3 usuario  wheel  96 Nov 28 10:12 com.apple.launchd.x2
ls terminou com 0
```

- O código depois do `execvp` não precisa de `if`. Se a execução chegou ali, o `exec` falhou com certeza
- O filho sai com `_exit` e não com `exit`, para não esvaziar de novo os buffers da `stdio.h` copiados do pai (ver `_exit.md`)
- O `127` é o código que o shell usa para "comando não encontrado", e ajuda o pai a diferenciar uma falha do `exec` de um erro do próprio programa

> Antes do `exec`, o filho pode mudar o ambiente que o novo programa vai receber: trocar o diretório com `chdir`, redirecionar a saída com `dup2` ou fechar descritores. Tudo isso continua valendo depois da troca (ver `dup.md` e `chdir.md`)

> Nunca monte o vetor de argumentos juntando texto do usuário em uma string para passar a um shell. Com o `exec` cada argumento vai separado, e um nome de arquivo com espaços ou com caracteres especiais do shell chega exatamente como foi escrito
