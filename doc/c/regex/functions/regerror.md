**regerror**

> `regex.h`

O `regerror` transforma um código de erro devolvido pelo `regcomp` ou pelo `regexec` em uma mensagem de texto, escrevendo essa mensagem em um buffer fornecido por você e devolvendo o tamanho que a mensagem completa precisa

> As funções da `regex.h` não usam o `errno`, então o `perror` e o `strerror` não servem para elas. O `regerror` faz o mesmo papel, só que recebendo o código diretamente (ver `doc/c/regex/summary.md`)

---

```c
#include <regex.h>

size_t regerror(int errcode, const regex_t *preg, char *errbuf, size_t errbuf_size);
```

- `errcode`: o código devolvido pelo `regcomp` ou pelo `regexec`

- `preg`: ponteiro para o `regex_t` usado na chamada que falhou. Algumas implementações usam ele para detalhar a mensagem

- `errbuf`: o buffer onde a mensagem vai ser escrita

- `errbuf_size`: o tamanho do buffer em bytes. Com `0`, nada é escrito em `errbuf`

---

> Devolve o tamanho que a mensagem completa precisa, contando o `\0`, mesmo que ela não tenha cabido inteira no buffer

> Escreve no máximo `errbuf_size - 1` caracteres e sempre coloca o `\0` no final, cortando a mensagem se o buffer for pequeno

> Se o valor devolvido for maior que `errbuf_size`, a mensagem foi cortada

> O texto da mensagem não é definido pelo POSIX e muda de um sistema para outro. Use a mensagem só para mostrar ao usuário e compare o código com as constantes, como `REG_EBRACK`, para tomar decisões

---

```c
regex_t re;
char erro[128];

int rc = regcomp(&re, "[a-z", REG_EXTENDED);  // falta o ]
if (rc != 0) {
    regerror(rc, &re, erro, sizeof(erro));
    fprintf(stderr, "regcomp: %s\n", erro);
}
```

```text
regcomp: Unmatched [, [^, [:, [., or [=
```

---

**Guardando o código antes de usar**

O código precisa ser guardado em uma variável, porque o `regerror` não tem como descobrir sozinho qual foi o erro:

```c
// errado, o código devolvido pelo regcomp foi perdido
if (regcomp(&re, padrao, REG_EXTENDED) != 0) {
    regerror(???, &re, erro, sizeof(erro));
}

// certo, o código fica em rc e é passado para o regerror
int rc = regcomp(&re, padrao, REG_EXTENDED);
if (rc != 0) {
    regerror(rc, &re, erro, sizeof(erro));
}
```

---

**Alocando o tamanho exato**

Chamando o `regerror` com buffer `NULL` e tamanho `0`, nada é escrito, mas o valor devolvido informa o tamanho exato da mensagem. É o mesmo padrão do `snprintf` (ver `doc/c/string/casting/snprintf.md`):

```c
int rc = regcomp(&re, padrao, REG_EXTENDED);
if (rc != 0) {
    size_t tamanho = regerror(rc, &re, NULL, 0);  // tamanho da mensagem, já contando o \0

    char *erro = malloc(tamanho);
    if (erro != NULL) {
        regerror(rc, &re, erro, tamanho);  // agora cabe inteira
        fprintf(stderr, "regcomp: %s\n", erro);
        free(erro);
    }
}
```

> Na prática as mensagens são curtas, e um buffer fixo de `128` ou `256` bytes basta. O tamanho exato só vale a pena quando a mensagem não pode ser cortada

---

**Uma função para os dois erros**

Como o `regcomp` e o `regexec` devolvem os códigos do mesmo jeito, uma função pequena evita repetir o buffer e o `fprintf` em cada chamada:

```c
static void mostrar_erro(const char *contexto, int rc, const regex_t *re)
{
    char erro[256];
    regerror(rc, re, erro, sizeof(erro));
    fprintf(stderr, "%s: %s\n", contexto, erro);
}

int rc = regcomp(&re, "a{2,1}", REG_EXTENDED);
if (rc != 0) {
    mostrar_erro("regcomp", rc, &re);  // regcomp: Invalid content of \{\}
    return 1;
}

rc = regexec(&re, texto, 0, NULL, 0);
if (rc != 0 && rc != REG_NOMATCH) {
    mostrar_erro("regexec", rc, &re);
}
```

> O `REG_NOMATCH` também tem mensagem, normalmente `No match`, mas ele não é um erro de verdade. Separe ele antes de chamar o `regerror`, para não mostrar como falha um texto que só não tinha o padrão

> O `regerror` pode ser chamado depois de um `regcomp` que falhou, mesmo o `regex_t` não sendo uma regex válida. O que não pode é chamar o `regfree` nesse `regex_t` (ver `regfree.md`)
