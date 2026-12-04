**regexec**

> `regex.h`

O `regexec` procura um padrão já compilado pelo `regcomp` dentro de uma string, dizendo se ele foi encontrado e, quando pedido, preenchendo um array de `regmatch_t` com as posições da ocorrência e de cada grupo `( )` do padrão

---

```c
#include <regex.h>

int regexec(const regex_t *preg, const char *string, size_t nmatch,
            regmatch_t pmatch[], int eflags);
```

- `preg`: ponteiro para o `regex_t` compilado com sucesso pelo `regcomp`

- `string`: o texto onde a busca será feita, terminado em `\0`

- `nmatch`: quantas posições do array `pmatch` podem ser preenchidas. `0` quando as posições não interessam

- `pmatch`: array de `regmatch_t` que recebe as posições encontradas. `NULL` quando `nmatch` é `0`

- `eflags`: flags que mudam como o início e o fim do texto são tratados, combinadas com `|`. `0` para o comportamento normal

---

> Devolve `0` quando encontrou o padrão, `REG_NOMATCH` quando não encontrou, ou outro código de erro, como `REG_ESPACE`, quando a busca falhou

> O `REG_NOMATCH` não é uma falha, é só a resposta "não encontrei". Trate ele separado dos outros códigos

> Encontra apenas a primeira ocorrência, a que começa mais à esquerda e, entre as que começam no mesmo lugar, a mais longa (ver `doc/c/regex/summary.md`)

> Não altera nem copia o texto. As posições do `pmatch` são contadas em bytes a partir do início de `string`

> Não altera o `regex_t`, então o mesmo padrão compilado pode ser usado por várias chamadas e por várias threads ao mesmo tempo

---

**Preenchimento do pmatch**

| Posição | O que guarda |
|---------|--------------|
| `pmatch[0]` | a ocorrência inteira |
| `pmatch[1]` | o primeiro grupo `( )` do padrão |
| `pmatch[2]` | o segundo grupo `( )` do padrão |
| `pmatch[n]` | o grupo `n`, contado pela ordem do `(` de abertura |

- Para receber todos os grupos, o array precisa de `re_nsub + 1` posições, uma para a ocorrência inteira e uma para cada grupo

- Um grupo que não participou da ocorrência fica com `rm_so` e `rm_eo` iguais a `-1`, como o `(-[0-9]+)?` quando o texto não tem o trecho opcional

- As posições do array depois do último grupo também ficam com `-1`

- Se `nmatch` for menor que a quantidade de grupos, os grupos que não couberem são ignorados

---

```c
regex_t re;
regmatch_t m[1];

regcomp(&re, "[0-9]+", REG_EXTENDED);

if (regexec(&re, "tenho 42 patos", 1, m, 0) == 0) {
    // m[0] == { 6, 8 }, "42"
}

regfree(&re);
```

---

**Lendo os grupos**

O trecho encontrado não é uma string separada, ele aponta para dentro do texto original. Para imprimir usa-se o `%.*s`, que recebe o tamanho e o início:

```c
const char *email = "pato@lago.com";
regex_t re;
regmatch_t m[3];

regcomp(&re, "^([^@]+)@(.+)$", REG_EXTENDED);
// re.re_nsub == 2, então o array precisa de 3 posições

if (regexec(&re, email, 3, m, 0) == 0) {
    int tam_usuario = m[1].rm_eo - m[1].rm_so;
    int tam_dominio = m[2].rm_eo - m[2].rm_so;

    printf("usuário: %.*s\n", tam_usuario, email + m[1].rm_so);
    printf("domínio: %.*s\n", tam_dominio, email + m[2].rm_so);
}

regfree(&re);
```

```text
usuário: pato
domínio: lago.com
```

> Para guardar o trecho como string própria, copie com `memcpy` para um buffer com `tamanho + 1` bytes e coloque o `\0` no final, já que o trecho no texto original não termina em `\0` (ver `doc/c/memory/memcpy.md`)

---

**Grupo opcional**

Um grupo marcado com `?` pode não participar da ocorrência. Nesse caso ele fica com `-1`, e o código precisa conferir antes de usar a posição:

```c
regex_t re;
regmatch_t m[3];

regcomp(&re, "^([a-z]+)(:[0-9]+)?$", REG_EXTENDED);

regexec(&re, "localhost:8080", 3, m, 0);
// m[2] == { 9, 14 }, ":8080"

const char *host = "localhost";
regexec(&re, host, 3, m, 0);
// m[2] == { -1, -1 }, o grupo da porta não participou

if (m[2].rm_so != -1) {
    printf("porta: %.*s\n", (int)(m[2].rm_eo - m[2].rm_so), host + m[2].rm_so);
} else {
    printf("sem porta\n");  // sem porta
}

regfree(&re);
```

> Usar um `rm_so` igual a `-1` como posição no texto acessa a memória antes do início da string, o que é comportamento indefinido

---

**Encontrando todas as ocorrências**

O `regexec` só devolve a primeira ocorrência. Para encontrar as próximas, a busca é repetida a partir do fim da anterior, avançando um ponteiro dentro do texto:

```c
const char *texto = "3 patos, 12 gansos e 150 marrecos";
const char *p = texto;
regex_t re;
regmatch_t m[1];
int eflags = 0;

regcomp(&re, "[0-9]+", REG_EXTENDED);

while (regexec(&re, p, 1, m, eflags) == 0) {
    printf("%.*s\n", (int)(m[0].rm_eo - m[0].rm_so), p + m[0].rm_so);

    // um padrão que aceita texto vazio devolve rm_eo == 0 e travaria o loop
    p += (m[0].rm_eo > 0) ? m[0].rm_eo : 1;
    if (*p == '\0') {
        break;
    }

    eflags = REG_NOTBOL;  // daqui em diante p não é mais o início da linha
}

regfree(&re);
```

```text
3
12
150
```

- As posições do `pmatch` são relativas ao ponteiro passado em `string`, e não ao texto original. Depois de avançar `p`, o início do trecho é `p + rm_so`

- A posição no texto original, quando precisar dela, é `(p - texto) + rm_so`

- Um padrão como `[0-9]*` encontra o texto vazio em qualquer posição, com `rm_so == rm_eo`. Sem avançar pelo menos um byte, o loop chamaria o `regexec` no mesmo lugar para sempre

---

**Flags**

| Flag | Efeito |
|------|--------|
| `REG_NOTBOL` | o início de `string` não é o início de uma linha, então o `^` não vale ali |
| `REG_NOTEOL` | o fim de `string` não é o fim de uma linha, então o `$` não vale ali |

- O `REG_NOTBOL` é usado ao continuar uma busca no meio do texto, como no loop acima. Sem ele, um padrão `^[0-9]+` encontraria números no meio do texto, porque cada novo `p` seria visto como o início de uma linha

- O `REG_NOTEOL` é usado quando o texto foi cortado em pedaços e o pedaço atual não é o final da linha de verdade

> Essas flags mudam só o `^` e o `$`. Elas não têm relação com o `REG_NEWLINE`, que é escolhido no `regcomp` e faz o `\n` separar linhas (ver `regcomp.md`)

---

**Separando os três resultados**

O valor devolvido tem três significados diferentes, e o `else` sozinho junta o "não encontrei" com uma falha real:

```c
int rc = regexec(&re, texto, 1, m, 0);

if (rc == 0) {
    // encontrou, m[0] tem a posição
} else if (rc == REG_NOMATCH) {
    // o texto não tem o padrão, resultado normal
} else {
    char erro[128];
    regerror(rc, &re, erro, sizeof(erro));
    fprintf(stderr, "regexec: %s\n", erro);  // falha de verdade, como falta de memória
}
```

> Na prática o `regexec` quase só devolve `0` ou `REG_NOMATCH`, já que os erros do padrão são pegos antes, no `regcomp`. A falha que sobra é a falta de memória durante a busca
