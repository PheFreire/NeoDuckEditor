**getopt**

> `unistd.h`

O `getopt` percorre os argumentos de linha de comando e separa as opções curtas, como `-v` e `-n 3`, devolvendo uma letra por vez e deixando o argumento de cada opção em uma variável global

```c
#include <unistd.h>

int getopt(int argc, char *const argv[], const char *optstring);

extern char *optarg;
extern int optind, opterr, optopt;
```

- `argc`, `argv`: os mesmos recebidos pelo `main`
- `optstring`: as letras aceitas como opção. Uma letra seguida de `:` precisa de um argumento

- Devolve a letra da próxima opção encontrada
- Devolve `'?'` quando encontra uma opção que não está em `optstring`, ou quando falta o argumento de uma opção que precisa de um
- Devolve `-1` quando as opções acabaram

As variáveis globais que o `getopt` usa:

- `optarg`: aponta para o argumento da opção atual, quando ela tem um
- `optind`: o índice, em `argv`, do próximo argumento a ser processado. Depois do último `getopt`, aponta para o primeiro argumento que não é opção
- `optopt`: a letra que causou o `'?'`
- `opterr`: com `0`, o `getopt` não mostra a própria mensagem de erro no `stderr`

```c
// "vn:o:" aceita -v sozinho, e -n e -o com um argumento cada
int opt = getopt(argc, argv, "vn:o:");
```

---

**Lendo as opções de um programa**

Um programa que aceita `-v` para mostrar mais detalhes, `-n` com um número de repetições, e depois uma lista de arquivos:

```c
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

int main(int argc, char *argv[])
{
    int detalhes = 0;
    int vezes = 1;
    int opt;

    while ((opt = getopt(argc, argv, "vn:")) != -1) {
        switch (opt) {
        case 'v':
            detalhes = 1;
            break;
        case 'n':
            vezes = atoi(optarg);  // o texto que veio depois do -n
            break;
        default:  // '?', o getopt já mostrou o erro
            fprintf(stderr, "uso: %s [-v] [-n vezes] arquivo...\n", argv[0]);
            return 1;
        }
    }

    // daqui em diante só sobraram os arquivos
    for (int i = optind; i < argc; i++) {
        printf("%s: %d vez(es)%s\n", argv[i], vezes, detalhes ? ", com detalhes" : "");
    }

    return 0;
}
```

```bash
./programa -v -n 3 a.txt b.txt
./programa -n3 a.txt
./programa -vn 2 a.txt
./programa -x a.txt
```

```text
a.txt: 3 vez(es), com detalhes
b.txt: 3 vez(es), com detalhes
a.txt: 3 vez(es)
a.txt: 2 vez(es), com detalhes
./programa: invalid option -- 'x'
uso: ./programa [-v] [-n vezes] arquivo...
```

- O argumento pode vir separado (`-n 3`) ou junto da letra (`-n3`)
- Várias opções sem argumento podem vir juntas, e `-vn 2` é o mesmo que `-v -n 2`
- Um `--` sozinho marca o fim das opções. Tudo depois dele é tratado como argumento comum, mesmo que comece com `-`

---

**Tratando os erros você mesmo**

Começando o `optstring` com `:`, o `getopt` não mostra mensagem nenhuma e devolve `':'` quando falta o argumento, separando esse caso de uma opção desconhecida:

```c
while ((opt = getopt(argc, argv, ":vn:")) != -1) {
    switch (opt) {
    case 'n':
        vezes = atoi(optarg);
        break;
    case ':':
        fprintf(stderr, "a opção -%c precisa de um valor\n", optopt);
        return 1;
    case '?':
        fprintf(stderr, "opção desconhecida: -%c\n", optopt);
        return 1;
    }
}
```

---

**A ordem dos argumentos**

- No Linux, o `getopt` reorganiza o `argv` e encontra opções mesmo depois dos arquivos, como em `./programa a.txt -v`
- No macOS, e em qualquer sistema com a variável de ambiente `POSIXLY_CORRECT` definida, ele para no primeiro argumento que não é opção, e o `-v` desse exemplo vira um nome de arquivo
- Para o programa funcionar igual nos dois, documente que as opções vêm antes dos arquivos

> Com `-std=c11` no Linux, a `unistd.h` esconde o `getopt` e as variáveis dele. Defina `_POSIX_C_SOURCE 200809L` antes de qualquer `#include`, ou compile com `-std=gnu11`

> O `getopt` só entende opções de uma letra. Para opções longas, como `--verbose` e `--output=arquivo`, existe o `getopt_long`, da `getopt.h`, que não faz parte do POSIX mas está disponível no Linux e no macOS

> O `atoi` não avisa quando o texto não é um número e devolve `0` nesse caso. Para validar o valor de uma opção, use o `strtol` e confira o ponteiro de fim
