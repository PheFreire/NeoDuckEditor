**chdir**

> `unistd.h`

O `chdir` muda o diretório de trabalho do processo, e a partir daí todo caminho relativo usado em `open`, `access`, `exec` e nas outras funções passa a ser contado a partir do novo diretório

```c
#include <unistd.h>

int chdir(const char *path);
int fchdir(int fd);
```

- `path`: o diretório para onde ir, absoluto ou relativo ao diretório atual
- `fd`: um descritor aberto em um diretório (só no `fchdir`)

- Devolve `0` em caso de sucesso e `-1` em caso de erro, com o motivo no `errno` (`ENOENT` quando o diretório não existe, `ENOTDIR` quando o caminho não é um diretório e `EACCES` quando falta permissão de execução nele)
- Muda o diretório do processo inteiro, para todas as threads ao mesmo tempo
- O filho criado com `fork` herda o diretório atual do pai, e ele continua valendo depois de um `exec`

```c
if (chdir("/tmp") == -1) {
    perror("chdir");
    return 1;
}

int fd = open("teste.txt", O_WRONLY | O_CREAT, 0644);  // cria /tmp/teste.txt
```

---

**Por que o cd é um comando do próprio shell**

O `chdir` só muda o diretório de quem chamou. Um programa que muda de diretório e termina não muda o diretório do shell que o rodou:

```c
#include <stdio.h>
#include <unistd.h>

int main(void)
{
    chdir("/tmp");

    char dir[256];
    printf("o programa está em %s\n", getcwd(dir, sizeof(dir)));
    return 0;
}
```

```bash
cd ~/projeto
./programa
pwd
```

```text
o programa está em /tmp
/home/usuario/projeto
```

- Se o `cd` fosse um programa separado, o shell faria um `fork`, o filho mudaria de diretório e terminaria, e o shell continuaria onde estava
- Por isso o `cd` é implementado dentro do próprio shell, que chama o `chdir` nele mesmo

---

**Indo e voltando**

Para entrar em um diretório por um tempo e depois voltar, guarde o diretório atual em um `fd` com `open` e volte com `fchdir`:

```c
#include <fcntl.h>
#include <unistd.h>

int volta = open(".", O_RDONLY);  // guarda onde estava

chdir("/var/log");
// ... trabalha com caminhos relativos a /var/log

fchdir(volta);  // volta para onde estava
close(volta);
```

- Guardar o caminho com `getcwd` e voltar com `chdir` também funciona, mas falha se o diretório original for renomeado no meio. O `fd` continua apontando para o mesmo diretório mesmo assim

> Mudar de diretório em um programa com threads afeta todas elas, inclusive as que estão abrindo arquivos com caminhos relativos naquele momento. Nesses programas, prefira montar caminhos absolutos ou usar o `openat`, da `fcntl.h`, que recebe o diretório de partida como um `fd`

> Um programa que roda como serviço costuma fazer `chdir("/")` no começo, para não manter preso um diretório que alguém pode querer desmontar ou apagar
