**isatty**

> `unistd.h`

O `isatty` diz se um descritor de arquivo está ligado a um terminal, permitindo que o programa se comporte de um jeito quando roda direto na tela e de outro quando a saída vai para um arquivo ou um pipe

> Um terminal (*tty*) é o dispositivo por onde uma pessoa digita e lê, como a janela do terminal. Quando você redireciona com `>` ou usa um `|`, o `fd` passa a ser um arquivo ou um pipe, e o programa continua funcionando igual, sem saber a diferença, a não ser que pergunte com o `isatty`

```c
#include <unistd.h>

int isatty(int fd);
```

- `fd`: o descritor a ser conferido

- Devolve `1` quando o `fd` é um terminal
- Devolve `0` quando não é, com o `errno` indicando o motivo (`ENOTTY` quando o `fd` é de outra coisa e `EBADF` quando não está aberto)

```c
if (isatty(STDOUT_FILENO)) {
    // a saída é a tela
} else {
    // a saída foi redirecionada
}
```

---

**Cores só no terminal**

Códigos de cor fazem sentido na tela, mas viram lixo dentro de um arquivo. Conferindo o `isatty`, o programa só manda as cores quando a saída é um terminal:

```c
#include <stdio.h>
#include <unistd.h>

int main(void)
{
    int cor = isatty(STDOUT_FILENO);

    const char *vermelho = cor ? "\033[31m" : "";
    const char *normal   = cor ? "\033[0m"  : "";

    printf("%serro:%s arquivo não encontrado\n", vermelho, normal);
    return 0;
}
```

```bash
./programa              # "erro:" aparece em vermelho
./programa > log.txt    # o log.txt fica só com o texto, sem os códigos
```

- É o que o `ls` e o `grep` fazem com a opção `--color=auto`

---

**Perguntando só quando tem alguém para responder**

Um programa que pede confirmação deve conferir a entrada. Se ela vem de um arquivo ou de um pipe, não há ninguém para ler a pergunta:

```c
if (isatty(STDIN_FILENO)) {
    printf("apagar tudo? (s/n) ");
    fflush(stdout);
    // lê a resposta do usuário
} else {
    fprintf(stderr, "sem terminal para confirmar, use a opção -f\n");
    return 1;
}
```

---

**O buffer da saída também muda**

A própria `stdio.h` faz essa mesma pergunta ao começar o programa. Quando o `stdout` é um terminal, o buffer é esvaziado a cada `\n`. Quando não é, ele só é esvaziado ao encher, em blocos de alguns KiB

- É por isso que um `printf` com `\n` aparece na hora no terminal, mas pode demorar para aparecer em `./programa | tee log.txt`
- Para ter a saída na hora mesmo sem terminal, chame `fflush(stdout)` depois de cada linha, ou `setvbuf(stdout, NULL, _IOLBF, 0)` no começo do `main`

> Em um programa rodando por `ssh` ou dentro de um editor, o resultado depende de como ele foi aberto. Para quem usa o programa poder escolher, ofereça também uma opção como `--color=always` ou `--color=never`, em vez de confiar só no `isatty`

> O `ttyname(fd)`, também da `unistd.h`, devolve o caminho do terminal, como `/dev/ttys003` no macOS ou `/dev/pts/2` no Linux, ou `NULL` quando o `fd` não é um terminal
