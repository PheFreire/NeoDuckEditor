**write**

> `unistd.h`

O `write` copia bytes de um buffer seu para um descritor de arquivo, seja ele um arquivo, o terminal, um pipe ou um socket, indo direto ao sistema sem passar pelo buffer da `stdio.h`

```c
#include <unistd.h>

ssize_t write(int fd, const void *buf, size_t count);
```

- `fd`: o descritor onde os bytes vão ser escritos
- `buf`: o buffer com os bytes a escrever
- `count`: quantos bytes de `buf` escrever

- Devolve quantos bytes foram escritos de fato, que pode ser **menos** que `count`
- Devolve `-1` em caso de erro, com o motivo no `errno`
- Não precisa de `\0` e não para nele. Escreve exatamente `count` bytes, então para uma string use `strlen` e não `sizeof`
- Em um arquivo, escreve na posição atual do `fd` e avança essa posição. Se o arquivo foi aberto com `O_APPEND`, toda escrita vai para o final

```c
const char *msg = "ola\n";
write(STDOUT_FILENO, msg, strlen(msg));  // ola
```

---

**Escrita parcial**

Em arquivos comuns a escrita parcial é rara, mas em pipes e sockets o `write` pode aceitar só uma parte quando o espaço do outro lado está acabando. Também acontece quando o disco enche no meio

Escrevendo todos os bytes, repetindo o `write` com o que faltou:

```c
#include <errno.h>
#include <unistd.h>

// devolve 0 se escreveu tudo ou -1 em erro
int escrever_tudo(int fd, const void *buf, size_t count)
{
    const char *p = buf;

    while (count > 0) {
        ssize_t n = write(fd, p, count);

        if (n == -1) {
            if (errno == EINTR) {
                continue;  // interrompido por um sinal, tenta de novo
            }
            return -1;
        }

        p += n;      // pula o que já foi escrito
        count -= n;  // e diminui o que falta
    }

    return 0;
}
```

---

**Misturando printf e write**

O `printf` guarda o texto no buffer da `stdio.h` e o `write` escreve na hora. Usando os dois no mesmo `fd`, a ordem na tela pode sair trocada:

```c
printf("primeiro\n");
write(STDOUT_FILENO, "segundo\n", 8);
```

```bash
./programa
./programa | cat
```

```text
primeiro
segundo
segundo
primeiro
```

- No terminal o `printf` esvazia o buffer a cada `\n`, então a ordem sai certa
- No pipe o buffer só é esvaziado quando enche ou no fim do programa, e o `segundo` do `write` passa na frente
- Chame `fflush(stdout)` antes do `write` sempre que misturar os dois

---

**Escrevendo em um pipe sem leitor**

Se ninguém mais tem o lado de leitura de um pipe ou de um socket aberto, o `write` gera o sinal `SIGPIPE`, cuja ação padrão é encerrar o processo sem mensagem nenhuma

- Com o `SIGPIPE` ignorado (`signal(SIGPIPE, SIG_IGN)`), o processo continua e o `write` devolve `-1` com `errno` igual a `EPIPE`
- É o que acontece em `./programa | head -1`: o `head` termina depois da primeira linha, e o programa morre na próxima escrita

> Para a saída de erro use `STDERR_FILENO`. Ela não tem buffer na `stdio.h`, então até o `fprintf(stderr, ...)` aparece na hora, e um `write` nela é seguro até dentro de um handler de sinal, onde o `printf` não pode ser usado

> Para sockets o `write` funciona como um `send` sem flags (ver `doc/c/socket/functions/unistd/write.md`)
