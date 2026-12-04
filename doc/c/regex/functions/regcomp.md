**regcomp**

> `regex.h`

O `regcomp` compila o texto de uma expressão regular em um `regex_t`, transformando o padrão escrito como string em uma estrutura interna pronta para ser usada pelo `regexec` quantas vezes forem precisas

> Compilar aqui não tem relação com o gcc. É o próprio programa, em tempo de execução, que lê o padrão, confere se ele é válido e monta a máquina de busca que o `regexec` vai percorrer (ver `doc/c/regex/summary.md`)

---

```c
#include <regex.h>

int regcomp(regex_t *preg, const char *pattern, int cflags);
```

- `preg`: ponteiro para o `regex_t` que vai receber o padrão compilado

- `pattern`: a string com a expressão regular

- `cflags`: flags que mudam como o padrão é lido, combinadas com `|`. `0` para usar o BRE sem nenhuma opção

---

> Devolve `0` em caso de sucesso, ou um código de erro como `REG_BADPAT`, `REG_EPAREN` ou `REG_ESPACE` em caso de falha. O código pode ser passado para o `regerror` para virar uma mensagem (ver `regerror.md`)

> Não usa o `errno`. O motivo da falha está só no valor devolvido, então guarde ele em uma variável antes de chamar o `regerror`

> Em caso de sucesso, preenche o `re_nsub` do `regex_t` com a quantidade de grupos `( )` do padrão

> Aloca memória por dentro, que só é devolvida pelo `regfree`. Todo `regcomp` que devolveu `0` precisa de um `regfree` (ver `regfree.md`)

> Se o `regcomp` falhar, o `regex_t` não é uma regex válida e não pode ser passado nem para o `regexec` nem para o `regfree`

---

**Flags**

| Flag | Efeito |
|------|--------|
| `REG_EXTENDED` | lê o padrão como ERE, com `+ ? \| ( ) { }` especiais sem barra |
| `REG_ICASE` | ignora a diferença entre maiúsculas e minúsculas |
| `REG_NOSUB` | só diz se encontrou ou não, sem preencher as posições |
| `REG_NEWLINE` | trata o `\n` como separador de linhas |

- As flags são bits, e são combinadas com `|`: `REG_EXTENDED | REG_ICASE`

- Sem `REG_EXTENDED` o padrão é lido como BRE, onde `+`, `?` e `|` não são especiais. Use `REG_EXTENDED` em todo código novo (ver `doc/c/regex/summary.md`)

---

```c
regex_t re;

int rc = regcomp(&re, "[0-9]+", REG_EXTENDED);
// rc == 0, re pronto para o regexec

regfree(&re);
```

---

**Tratando um padrão inválido**

O código devolvido é o que diz o que está errado no padrão, e ele é passado para o `regerror` junto com o próprio `regex_t`:

```c
regex_t re;
char erro[128];

int rc = regcomp(&re, "([0-9]+", REG_EXTENDED);  // falta o )
if (rc != 0) {
    regerror(rc, &re, erro, sizeof(erro));
    fprintf(stderr, "regcomp: %s\n", erro);
    return 1;
}
```

```text
regcomp: Unmatched ( or \(
```

> O texto da mensagem muda de um sistema para outro. No macOS a mesma falha aparece como `parentheses not balanced`. Para tomar decisões no código compare o valor devolvido com as constantes, como `rc == REG_EPAREN`, e use a mensagem só para mostrar ao usuário

---

**REG_ICASE**

Com `REG_ICASE` o padrão escrito em minúsculas também encontra maiúsculas, sem precisar escrever `[Pp][Aa][Tt][Oo]`:

```c
regex_t re;

regcomp(&re, "pato", REG_EXTENDED | REG_ICASE);

regexec(&re, "O PATO nada", 0, NULL, 0);  // 0, encontrou
regexec(&re, "o Pato nada", 0, NULL, 0);  // 0, encontrou

regfree(&re);
```

> O que conta como maiúscula e minúscula segue o locale. No locale padrão `"C"`, o `REG_ICASE` não liga `"Ç"` a `"ç"`

---

**REG_NOSUB**

Quando só importa saber se o texto segue o padrão, o `REG_NOSUB` avisa o `regcomp` que as posições nunca vão ser pedidas, e o `regexec` pode pular o trabalho de calculá-las:

```c
regex_t re;

regcomp(&re, "^[[:digit:]]+$", REG_EXTENDED | REG_NOSUB);

if (regexec(&re, "12345", 0, NULL, 0) == 0) {
    printf("só tem dígitos\n");
}

regfree(&re);
```

> Com `REG_NOSUB`, o `regexec` não preenche as posições e o conteúdo do `pmatch` não é garantido, então passe `0` e `NULL` no `nmatch` e no `pmatch`

---

**REG_NEWLINE**

Sem a flag, o `\n` é um caractere comum: o `.` encontra ele, e o `^` e o `$` só valem no início e no fim do texto inteiro. Com `REG_NEWLINE` o texto passa a ser visto como várias linhas:

```c
const char *texto = "nome: pato\nidade: 3";
regex_t re;

regcomp(&re, "^idade", REG_EXTENDED);
regexec(&re, texto, 0, NULL, 0);  // REG_NOMATCH, ^ só vale no início do texto
regfree(&re);

regcomp(&re, "^idade", REG_EXTENDED | REG_NEWLINE);
regexec(&re, texto, 0, NULL, 0);  // 0, ^ também vale logo depois de cada \n
regfree(&re);
```

- Com `REG_NEWLINE`, o `^` vale também logo depois de cada `\n` e o `$` logo antes de cada `\n`

- O `.` e as listas negadas como `[^a]` deixam de encontrar o `\n`, então uma ocorrência nunca atravessa duas linhas

---

**Compilando uma vez só**

O `regcomp` é a parte cara do uso de regex. Compilar o mesmo padrão a cada chamada de função desperdiça tempo e, se faltar o `regfree`, vaza memória a cada volta:

```c
// errado, compila o mesmo padrão a cada linha lida
while (fgets(linha, sizeof(linha), arquivo) != NULL) {
    regcomp(&re, "erro", REG_EXTENDED);
    if (regexec(&re, linha, 0, NULL, 0) == 0) {
        printf("%s", linha);
    }
    regfree(&re);
}

// certo, compila antes do loop e reaproveita o regex_t
regcomp(&re, "erro", REG_EXTENDED);
while (fgets(linha, sizeof(linha), arquivo) != NULL) {
    if (regexec(&re, linha, 0, NULL, 0) == 0) {
        printf("%s", linha);
    }
}
regfree(&re);
```

> Lembre que a string do padrão passa pelo compilador C antes de chegar no `regcomp`. Para procurar um ponto literal o código precisa de `"\\."`, já que `"\."` chega no `regcomp` como `.` e encontra qualquer caractere (ver `doc/c/regex/summary.md`)
