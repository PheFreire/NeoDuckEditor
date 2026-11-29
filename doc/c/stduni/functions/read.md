**read**

> `unistd.h`

O `read` lê bytes de um descritor de arquivo e copia para um buffer seu, e funciona do mesmo jeito para arquivos, terminal, pipes e sockets, porque para o sistema todos eles são apenas um `fd`

> Um descritor de arquivo (`fd`) é um número inteiro que o sistema devolve quando você abre algo, como um arquivo com `open` ou um socket com `socket`. Todo processo já começa com três abertos: `0` para a entrada padrão (`STDIN_FILENO`), `1` para a saída padrão (`STDOUT_FILENO`) e `2` para a saída de erro (`STDERR_FILENO`)

```c
#include <unistd.h>

ssize_t read(int fd, void *buf, size_t count);
```

- `fd`: o descritor de onde os bytes vão ser lidos
- `buf`: o buffer onde os bytes lidos vão ser copiados
- `count`: o máximo de bytes que cabem em `buf`

- Devolve quantos bytes foram lidos de fato, que pode ser **menos** que `count`
- Devolve `0` quando chegou ao fim (EOF): o fim do arquivo, o outro lado do pipe ou do socket fechou, ou o usuário apertou `Ctrl+D` no terminal
- Devolve `-1` em caso de erro, com o motivo no `errno`
- Cada `read` avança a posição do `fd`, então a próxima chamada continua de onde a anterior parou
- Quando não há nada para ler ainda, como em um terminal ou um pipe vazio, o `read` bloqueia até chegar algum dado

```c
char buf[128];
ssize_t n = read(STDIN_FILENO, buf, sizeof(buf));  // espera o usuário digitar e apertar Enter
```

> O `read` trabalha com bytes e não com strings. Ele não coloca o `\0` no final, então para usar o conteúdo como string leia no máximo `sizeof(buf) - 1` bytes e escreva o `\0` na posição `n`

> O tipo `ssize_t` é um `size_t` com sinal, e existe justamente para caber o `-1` de erro junto com a quantidade de bytes. Guarde o retorno em `ssize_t`, nunca em `size_t`, ou o `-1` vira um número gigante

---

**Lendo um arquivo inteiro**

O arquivo é aberto com o `open`, da `fcntl.h`, e lido em pedaços até o `read` devolver `0`:

```c
#include <fcntl.h>
#include <stdio.h>
#include <unistd.h>

int main(void)
{
    int fd = open("notas.txt", O_RDONLY);
    if (fd == -1) {
        perror("open");
        return 1;
    }

    char buf[4096];
    ssize_t n;

    // cada volta lê até 4096 bytes, o último pedaço costuma vir menor
    while ((n = read(fd, buf, sizeof(buf))) > 0) {
        write(STDOUT_FILENO, buf, n);  // escreve exatamente os n bytes lidos
    }

    if (n == -1) {
        perror("read");
    }

    close(fd);
    return 0;
}
```

- O laço para com `0` no fim do arquivo e com `-1` em caso de erro, por isso a condição é `> 0`
- O `write` recebe `n` e não `sizeof(buf)`. No último pedaço o buffer só está preenchido até `n`, e o resto é lixo da volta anterior

---

**Leitura parcial**

Pedir `count` bytes não garante receber `count` bytes. Em um arquivo comum isso só acontece perto do fim, mas em pipes, sockets e no terminal o `read` devolve o que já chegou, mesmo que seja pouco

Lendo exatamente `count` bytes, repetindo o `read` até completar:

```c
#include <errno.h>
#include <unistd.h>

// devolve quantos bytes leu, menos que count só se chegou ao fim, ou -1 em erro
ssize_t ler_tudo(int fd, void *buf, size_t count)
{
    char *p = buf;
    size_t lidos = 0;

    while (lidos < count) {
        ssize_t n = read(fd, p + lidos, count - lidos);

        if (n == 0) {
            break;  // fim antes de completar
        }
        if (n == -1) {
            if (errno == EINTR) {
                continue;  // um sinal interrompeu antes de ler algo, tenta de novo
            }
            return -1;
        }

        lidos += n;
    }

    return lidos;
}
```

> O `EINTR` aparece quando um sinal com handler chega enquanto o `read` está bloqueado esperando dados. Não é um erro de verdade, e o certo é chamar o `read` de novo

---

**Erros comuns**

| `errno` | Quando acontece |
|---------|-----------------|
| `EBADF` | o `fd` não está aberto, ou foi aberto só para escrita |
| `EINTR` | um sinal interrompeu a espera antes de qualquer byte ser lido |
| `EAGAIN` | o `fd` está em modo não bloqueante e não há nada para ler agora |
| `EISDIR` | o `fd` é de um diretório |
| `EFAULT` | o `buf` aponta para fora da memória do programa |

> Para sockets o `read` funciona como um `recv` sem flags (ver `doc/c/socket/functions/unistd/read.md`)

> O `fread`, da `stdio.h`, também lê arquivos, mas passa por um buffer próprio e trabalha com `FILE *`. O `read` vai direto ao sistema a cada chamada, então ler de 1 em 1 byte com ele é muito mais lento que com `fread` ou `getc`
