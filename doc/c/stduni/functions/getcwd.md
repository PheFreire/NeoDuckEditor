**getcwd**

> `unistd.h`

O `getcwd` escreve em um buffer o caminho absoluto do diretório de trabalho atual do processo, aquele usado como ponto de partida para todo caminho relativo

> O diretório de trabalho é uma propriedade de cada processo. Quando você roda um programa pelo terminal, ele começa no diretório em que o shell estava, e um `open("notas.txt", ...)` procura o arquivo ali, e não onde o executável está

```c
#include <unistd.h>

char *getcwd(char *buf, size_t size);
```

- `buf`: o buffer onde o caminho vai ser escrito
- `size`: o tamanho de `buf` em bytes, contando o `\0` do final

- Devolve o próprio `buf` em caso de sucesso, já com o `\0`
- Devolve `NULL` em caso de erro, com o motivo no `errno`
	- `ERANGE`: o caminho não cabe em `size` bytes
	- `ENOENT`: o diretório atual foi apagado depois que o processo entrou nele
	- `EACCES`: sem permissão de leitura em algum diretório do caminho

```c
char dir[PATH_MAX];  // PATH_MAX vem da limits.h

if (getcwd(dir, sizeof(dir)) != NULL) {
    printf("estou em %s\n", dir);  // estou em /home/usuario/projeto
} else {
    perror("getcwd");
}
```

---

**Deixando o sistema alocar**

No Linux e no macOS, passar `NULL` em `buf` e `0` em `size` faz o `getcwd` alocar um buffer do tamanho exato com `malloc`. Isso não faz parte do POSIX, mas evita ter que adivinhar o tamanho:

```c
char *dir = getcwd(NULL, 0);

if (dir != NULL) {
    printf("%s\n", dir);
    free(dir);  // a memória foi alocada pelo getcwd, quem libera é você
}
```

---

**Crescendo o buffer até caber**

Sem contar com a extensão do `NULL`, a forma portátil é tentar com um tamanho e dobrar enquanto o erro for `ERANGE`:

```c
#include <errno.h>
#include <stdlib.h>
#include <unistd.h>

char *diretorio_atual(void)
{
    size_t size = 128;
    char *buf = NULL;

    for (;;) {
        char *novo = realloc(buf, size);
        if (novo == NULL) {
            free(buf);
            return NULL;
        }
        buf = novo;

        if (getcwd(buf, size) != NULL) {
            return buf;  // coube
        }
        if (errno != ERANGE) {
            free(buf);
            return NULL;  // erro de verdade
        }

        size *= 2;  // não coube, tenta com o dobro
    }
}
```

> O `getcwd` mostra o diretório do processo, e não o do executável. Rodando `./build/programa` de dentro de `/home/usuario/projeto`, ele devolve `/home/usuario/projeto` e não `/home/usuario/projeto/build`

> Para mudar o diretório de trabalho use o `chdir` (ver `chdir.md`)
