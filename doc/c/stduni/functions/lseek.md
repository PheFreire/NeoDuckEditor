**lseek**

> `unistd.h`

O `lseek` muda a posição de leitura e escrita de um descritor de arquivo, escolhendo em qual byte o próximo `read` ou `write` vai começar

> Todo `fd` aberto em um arquivo guarda uma posição (o *offset*), que começa em `0` e avança a cada `read` e `write`. O `lseek` não lê nem escreve nada, ele só move essa posição

```c
#include <unistd.h>

off_t lseek(int fd, off_t offset, int whence);
```

- `fd`: o descritor do arquivo
- `offset`: quantos bytes andar, pode ser negativo para voltar
- `whence`: a partir de onde o `offset` é contado
	- `SEEK_SET`: do começo do arquivo
	- `SEEK_CUR`: da posição atual
	- `SEEK_END`: do fim do arquivo

- Devolve a nova posição, contada em bytes a partir do começo do arquivo
- Devolve `-1` em caso de erro, com o motivo no `errno`
- Não funciona em pipes, sockets e terminais, que não têm posição. Nesses casos devolve `-1` com `errno` igual a `ESPIPE`
- Uma posição negativa é erro (`EINVAL`), mas uma posição depois do fim do arquivo é permitida

```c
lseek(fd, 0, SEEK_SET);    // volta para o começo
lseek(fd, 10, SEEK_CUR);   // pula 10 bytes para frente
lseek(fd, -4, SEEK_END);   // vai para os últimos 4 bytes
off_t pos = lseek(fd, 0, SEEK_CUR);  // só descobre a posição atual, sem mover
```

---

**Descobrindo o tamanho de um arquivo**

Indo até o fim com `SEEK_END`, o valor devolvido é o tamanho do arquivo em bytes:

```c
#include <fcntl.h>
#include <stdio.h>
#include <unistd.h>

int main(void)
{
    int fd = open("foto.png", O_RDONLY);
    if (fd == -1) {
        perror("open");
        return 1;
    }

    off_t tamanho = lseek(fd, 0, SEEK_END);  // a posição do fim é o tamanho
    lseek(fd, 0, SEEK_SET);                  // volta para o começo antes de ler

    printf("%lld bytes\n", (long long)tamanho);

    close(fd);
    return 0;
}
```

```text
48213 bytes
```

> O `off_t` não tem um tamanho fixo e não existe um formato do `printf` só para ele. O cast para `long long` com `%lld` funciona em qualquer sistema

> Para só saber o tamanho, sem abrir o arquivo, o `stat`, da `sys/stat.h`, devolve isso no campo `st_size`

---

**Lendo um registro no meio do arquivo**

Em um arquivo de registros do mesmo tamanho, a posição do registro `i` é `i * sizeof(registro)`, e dá para ir direto nele sem ler os anteriores:

```c
struct aluno {
    int id;
    char nome[32];
    float media;
};

struct aluno a;

lseek(fd, 5 * sizeof(struct aluno), SEEK_SET);  // pula os registros 0 a 4
read(fd, &a, sizeof(a));                        // lê o registro 5
```

---

**Buracos no arquivo**

Mover a posição para depois do fim e escrever ali cria um "buraco": os bytes no meio não foram escritos, e quem lê recebe `0` neles

```c
lseek(fd, 1000000, SEEK_SET);
write(fd, "x", 1);  // o arquivo passa a ter 1000001 bytes
```

- Na maioria dos sistemas de arquivos o buraco não ocupa espaço no disco. O `ls -l` mostra o tamanho todo, mas o `du` mostra quase nada
- Só o `lseek` sozinho não muda o tamanho do arquivo. É o `write` depois dele que estende

> O `fseek`, da `stdio.h`, faz o mesmo para um `FILE *`. Não use `lseek` no `fd` de um `FILE *` que já foi usado, porque o buffer da `stdio.h` fica fora de sincronia com a posição real

> Depois de um `fork` ou de um `dup`, as cópias do descritor dividem a mesma posição. Um `lseek` ou um `read` em uma delas move a posição de todas (ver `dup.md`)
