**regex.h**

> `regex.h`

A `regex.h` é o header do POSIX para trabalhar com expressões regulares em C: transformar um padrão de texto em uma estrutura pronta para busca, procurar esse padrão dentro de strings, descobrir onde cada parte do padrão foi encontrada e traduzir os erros em mensagens legíveis

> Uma expressão regular (regex) é uma string que descreve um formato de texto em vez de um texto fixo. O `strstr` procura exatamente `"2024"`, enquanto a regex `"[0-9]{4}"` procura qualquer sequência de quatro dígitos, como `"2024"`, `"1999"` ou `"0042"`

```c
#include <regex.h>
```

- Ela não faz parte do padrão C, e sim do POSIX, então funciona no Linux e no macOS, mas não existe no Windows sem uma camada de compatibilidade

- Não precisa de nenhuma flag de compilação extra, as funções já estão na libc do sistema

- Com `-std=c11` no Linux, defina `_POSIX_C_SOURCE 200809L` antes de qualquer `#include` ou compile com `-std=gnu11`, como nas outras partes do POSIX

```c
#define _POSIX_C_SOURCE 200809L  // libera as funções do POSIX com -std=c11

#include <regex.h>
```

---

**Fluxo de uso**

Toda regex passa pelas mesmas etapas. O padrão é compilado uma vez, usado em quantas buscas forem precisas e liberado no final:

```text
"[0-9]+"  →  regcomp  →  regex_t (padrão compilado)
                              │
                              ├── regexec(texto 1)  →  0 ou REG_NOMATCH
                              ├── regexec(texto 2)  →  0 ou REG_NOMATCH
                              └── regexec(texto n)  →  0 ou REG_NOMATCH
                              │
                         regfree  →  memória do regex_t liberada

regcomp ou regexec deu erro  →  regerror  →  mensagem em texto
```

- O `regcomp` é a etapa cara, porque transforma o texto do padrão em uma máquina de busca interna. Compile fora dos loops

- O `regexec` é a etapa barata e pode ser repetida com o mesmo `regex_t` para textos diferentes

- O `regfree` só é chamado para um `regex_t` que foi compilado com sucesso

---

**regex_t**

O `regex_t` guarda o padrão compilado. Ele é uma struct cujo conteúdo interno muda de um sistema para outro, e o único campo garantido pelo POSIX é o `re_nsub`:

```c
typedef struct {
    size_t re_nsub;  // quantidade de subexpressões entre parênteses no padrão
    // ... campos internos da implementação, não devem ser acessados
} regex_t;
```

- Declarar um `regex_t` só reserva o espaço. Ele só vira uma regex válida depois que o `regcomp` devolve `0`

- O `re_nsub` é preenchido pelo `regcomp` e diz quantos grupos `( )` o padrão tem. Ele é usado para dimensionar o array de `regmatch_t`

- O `regcomp` aloca memória por dentro e guarda os ponteiros dentro do `regex_t`, por isso ele precisa de um `regfree` no final

- Não copie um `regex_t` com `=` ou `memcpy` para usar as duas cópias. As duas apontam para a mesma memória interna, e um `regfree` em uma delas invalida a outra

```c
regex_t re;  // só o espaço, ainda não é uma regex

regcomp(&re, "([a-z]+)@([a-z]+)", REG_EXTENDED);
// re.re_nsub == 2, um para cada par de parênteses
```

---

**regmatch_t e regoff_t**

O `regmatch_t` guarda onde uma parte do padrão foi encontrada dentro do texto, na forma de duas posições em bytes:

```c
typedef struct {
    regoff_t rm_so;  // posição do primeiro byte encontrado (start offset)
    regoff_t rm_eo;  // posição logo depois do último byte encontrado (end offset)
} regmatch_t;
```

- O `regoff_t` é um tipo inteiro com sinal, grande o bastante para guardar qualquer posição dentro da string. O sinal existe porque `-1` marca um grupo que não participou da ocorrência

- O tamanho do trecho encontrado é `rm_eo - rm_so`, e ele começa em `texto + rm_so`

- O trecho não é uma string separada. Ele aponta para dentro do texto original, então para usá-lo como string é preciso copiar com `memcpy` ou imprimir com `%.*s`

- O `regexec` recebe um array de `regmatch_t`. A posição `0` guarda a ocorrência inteira, a `1` o primeiro grupo `( )`, a `2` o segundo, e assim por diante

```c
// texto: "pato@lago"
// padrão: "([a-z]+)@([a-z]+)"

// m[0] == { 0, 9 }  →  "pato@lago", a ocorrência inteira
// m[1] == { 0, 4 }  →  "pato", o primeiro grupo
// m[2] == { 5, 9 }  →  "lago", o segundo grupo

printf("%.*s\n", (int)(m[1].rm_eo - m[1].rm_so), texto + m[1].rm_so);  // pato
```

---

**BRE e ERE**

O POSIX define duas sintaxes de regex. A escolha é feita no `regcomp`: sem flag o padrão é lido como BRE (Basic Regular Expression), e com `REG_EXTENDED` como ERE (Extended Regular Expression)

| Recurso | BRE (padrão) | ERE (`REG_EXTENDED`) |
|---------|--------------|----------------------|
| grupo | `\(abc\)` | `(abc)` |
| repetição exata | `a\{3\}` | `a{3}` |
| uma ou mais vezes | não existe no POSIX | `a+` |
| zero ou uma vez | não existe no POSIX | `a?` |
| alternativa | não existe no POSIX | `gato\|pato` |
| referência a um grupo anterior | `\(a\)\1` | não garantido pelo POSIX |

- No BRE, `( ) { } + ? |` sem barra são caracteres comuns. No ERE eles já são especiais e a barra serve para usá-los como caracteres comuns, como em `\(`

- O ERE é a sintaxe usada pelo `grep -E` e é a mais próxima das regex de outras linguagens. Use `REG_EXTENDED` em todo código novo

> Parte do que não existe no BRE do POSIX, como `\+` e `\|`, funciona no Linux por ser uma extensão da glibc, mas falha em outros sistemas. Com `REG_EXTENDED` o mesmo padrão funciona em todos

---

**Sintaxe do ERE**

| Padrão | O que encontra |
|--------|----------------|
| `.` | qualquer caractere |
| `^` | o início da linha |
| `$` | o fim da linha |
| `*` | o item anterior zero ou mais vezes |
| `+` | o item anterior uma ou mais vezes |
| `?` | o item anterior zero ou uma vez |
| `{n}` | o item anterior exatamente `n` vezes |
| `{n,m}` | o item anterior de `n` até `m` vezes |
| `[abc]` | um dos caracteres da lista |
| `[^abc]` | qualquer caractere fora da lista |
| `[a-z]` | um caractere do intervalo |
| `( )` | agrupa e marca uma subexpressão para o `regmatch_t` |
| `a\|b` | `a` ou `b` |

Dentro dos colchetes existem as classes de caracteres, que são a forma POSIX de escrever os atalhos de outras linguagens:

| Classe | Equivale a | Atalho em outras linguagens |
|--------|------------|-----------------------------|
| `[[:digit:]]` | `[0-9]` | `\d` |
| `[[:alpha:]]` | letras | — |
| `[[:alnum:]]` | letras e dígitos | — |
| `[[:space:]]` | espaço, tab, quebra de linha | `\s` |
| `[[:upper:]]` | letras maiúsculas | — |
| `[[:lower:]]` | letras minúsculas | — |
| `[[:punct:]]` | pontuação | — |

- A classe é escrita entre colchetes duplos. O `[:digit:]` é a classe e o colchete de fora é a lista, então `[[:digit:]_]` encontra um dígito ou um `_`

- As classes seguem as mesmas regras das funções da `ctype.h`, como `isdigit` e `isalpha` (ver `doc/c/ctype/summary.md`)

> O POSIX não tem `\d`, `\w`, `\s`, quantificadores preguiçosos como `*?` nem lookahead. Alguns deles funcionam na glibc como extensão, mas para o código funcionar em qualquer sistema use as classes `[[:digit:]]` e similares

---

**Barra invertida dentro de string C**

O padrão passa por dois leitores antes de chegar na regex: primeiro o compilador C lê a string, depois o `regcomp` lê o padrão. Cada um consome uma barra invertida:

```c
// no código C          // o que o regcomp recebe    // o que a regex encontra
"\\."                   // \.                         // um ponto literal
"\\("                   // \(                         // um parêntese literal (ERE)
"\\\\"                  // \\                         // uma barra invertida literal
"."                     // .                          // qualquer caractere
```

- Escrever `"\."` no código não funciona: o compilador avisa que `\.` não é uma sequência de escape válida e descarta a barra, então o `regcomp` recebe só o `.`, que encontra qualquer caractere

- Para um ponto, um caractere especial dentro de colchetes também resolve sem barra: `"[.]"` encontra só um ponto literal

---

**Como a busca escolhe a ocorrência**

O POSIX define que o `regexec` devolve a ocorrência que começa mais à esquerda no texto e, entre as que começam na mesma posição, a mais longa

```c
// texto: "o patolino"

// padrão "pato|patolino"  →  m[0] == { 2, 10 }, "patolino", a mais longa ganha mesmo sendo a segunda alternativa
// padrão "[a-z]+"         →  m[0] == { 0, 1 }, "o", a que começa mais à esquerda ganha mesmo sendo curta
// padrão "p[a-z]*"        →  m[0] == { 2, 10 }, "patolino", o * vai até onde dá
```

- Na maioria das outras linguagens, a primeira alternativa que der certo ganha, e `pato|patolino` encontraria só `"pato"`. No POSIX a mais longa ganha

- O `regexec` só encontra uma ocorrência por chamada. Para encontrar todas é preciso chamar de novo a partir do fim da anterior (ver `functions/regexec.md`)

- Sem `^` e `$`, o padrão pode aparecer em qualquer lugar do texto. Para validar que o texto inteiro segue o formato, coloque `^` no início e `$` no fim do padrão

---

**Códigos de erro**

O `regcomp` e o `regexec` não usam o `errno`. Eles devolvem o código de erro diretamente, e o `regerror` transforma esse código em texto

| Código | Quando acontece |
|--------|-----------------|
| `REG_NOMATCH` | o `regexec` não encontrou o padrão, não é um erro de verdade |
| `REG_BADPAT` | padrão inválido |
| `REG_EBRACK` | colchete `[` sem o `]` |
| `REG_EPAREN` | parêntese `(` sem o `)` |
| `REG_EBRACE` | chave `{` sem o `}` |
| `REG_BADBR` | conteúdo inválido dentro de `{ }`, como `{3,1}` |
| `REG_ERANGE` | intervalo inválido, como `[z-a]` |
| `REG_ECTYPE` | nome de classe desconhecido, como `[[:digito:]]` |
| `REG_EESCAPE` | barra invertida no final do padrão |
| `REG_ESUBREG` | referência a um grupo que não existe, como `\2` com um grupo só |
| `REG_BADRPT` | repetição sem nada antes, como `*abc` ou `+` sozinho |
| `REG_ECOLLATE` | elemento de ordenação inválido dentro de colchetes |
| `REG_ESPACE` | faltou memória para compilar ou executar |

---

**Funções**

| Função | O que faz | Ver |
|--------|-----------|-----|
| `regcomp` | compila o texto do padrão em um `regex_t` | `functions/regcomp.md` |
| `regexec` | procura o padrão compilado dentro de uma string | `functions/regexec.md` |
| `regerror` | transforma um código de erro em mensagem | `functions/regerror.md` |
| `regfree` | libera a memória alocada pelo `regcomp` | `functions/regfree.md` |

---

**Uso base**

Validando se uma string tem o formato de uma data `AAAA-MM-DD` e extraindo o ano, o mês e o dia:

```c
#include <regex.h>
#include <stdio.h>

int main(void)
{
    regex_t re;
    regmatch_t m[4];  // ocorrência inteira + 3 grupos
    char erro[128];

    // ^ e $ obrigam o texto inteiro a seguir o formato
    int rc = regcomp(&re, "^([0-9]{4})-([0-9]{2})-([0-9]{2})$", REG_EXTENDED);
    if (rc != 0) {
        regerror(rc, &re, erro, sizeof(erro));
        fprintf(stderr, "regcomp: %s\n", erro);
        return 1;  // regcomp falhou, não chama regfree
    }

    const char *data = "2024-03-15";

    rc = regexec(&re, data, 4, m, 0);
    if (rc == 0) {
        printf("ano: %.*s\n", (int)(m[1].rm_eo - m[1].rm_so), data + m[1].rm_so);  // ano: 2024
        printf("mês: %.*s\n", (int)(m[2].rm_eo - m[2].rm_so), data + m[2].rm_so);  // mês: 03
        printf("dia: %.*s\n", (int)(m[3].rm_eo - m[3].rm_so), data + m[3].rm_so);  // dia: 15
    } else if (rc == REG_NOMATCH) {
        printf("formato inválido\n");
    } else {
        regerror(rc, &re, erro, sizeof(erro));
        fprintf(stderr, "regexec: %s\n", erro);
    }

    regfree(&re);
    return 0;
}
```

> A regex só confere o formato, e não o significado. `"2024-13-99"` passa por esse padrão, então conferir se o mês vai até `12` e o dia até `31` fica para o código depois da busca

---

**Especificações de execução**

- **Threads**: um `regex_t` já compilado pode ser usado pelo `regexec` em várias threads ao mesmo tempo, porque o `regexec` não altera o padrão. O `regcomp` e o `regfree` de um mesmo `regex_t` não podem acontecer enquanto alguma thread ainda o usa (ver `doc/c/thread/pthread/summary.md`)

- **Memória**: o `regcomp` aloca na heap e só o `regfree` devolve essa memória. Compilar dentro de um loop sem o `regfree` vaza memória a cada volta

- **Locale**: as classes como `[[:alpha:]]`, os intervalos como `[a-z]` e a flag `REG_ICASE` seguem o locale ativo. No locale padrão `"C"`, letras acentuadas não são `[[:alpha:]]` e o `.` encontra um byte só. Depois de `setlocale(LC_ALL, "")` com um locale UTF-8, o `.` encontra um caractere inteiro, mesmo que ele ocupe mais de um byte

- **Posições em bytes**: o `rm_so` e o `rm_eo` são sempre contados em bytes, mesmo com locale UTF-8. Em `"maçã"`, o `ç` ocupa dois bytes e desloca todas as posições depois dele

- **Desempenho**: o `regcomp` custa bem mais que o `regexec`. Compile cada padrão uma vez, de preferência no início do programa, e reaproveite o `regex_t`

```c
#include <locale.h>

setlocale(LC_ALL, "");  // passa a usar o locale do sistema, normalmente UTF-8

regcomp(&re, "^[[:alpha:]]+$", REG_EXTENDED);
regexec(&re, "maçã", 0, NULL, 0);  // 0, encontrou. Sem o setlocale, devolveria REG_NOMATCH
```

**Veja na ordem**
- `doc/c/regex/functions/regcomp.md`
- `doc/c/regex/functions/regexec.md`
- `doc/c/regex/functions/regerror.md`
- `doc/c/regex/functions/regfree.md`
