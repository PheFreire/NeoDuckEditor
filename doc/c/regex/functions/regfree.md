**regfree**

> `regex.h`

O `regfree` libera a memória que o `regcomp` alocou por dentro do `regex_t`, encerrando o uso daquele padrão compilado e deixando o `regex_t` pronto para receber um novo `regcomp`

---

```c
#include <regex.h>

void regfree(regex_t *preg);
```

- `preg`: ponteiro para o `regex_t` que foi compilado com sucesso pelo `regcomp`

---

> Não devolve nada

> Libera só a memória interna do padrão, e não o próprio `regex_t`. Se o `regex_t` foi criado com `malloc`, ainda é preciso um `free` depois do `regfree` (ver `doc/c/memory/free.md`)

> Só pode ser chamado em um `regex_t` cujo `regcomp` devolveu `0`. Chamar depois de um `regcomp` que falhou, ou em um `regex_t` que nunca passou pelo `regcomp`, é comportamento indefinido

> Chamar duas vezes no mesmo `regex_t` é comportamento indefinido, assim como chamar o `free` duas vezes no mesmo ponteiro

> Depois do `regfree`, o `regex_t` não pode mais ser usado no `regexec`. Para usá-lo de novo é preciso outro `regcomp`

---

```c
regex_t re;

if (regcomp(&re, "[0-9]+", REG_EXTENDED) == 0) {
    regexec(&re, "42", 0, NULL, 0);
    regfree(&re);  // regcomp deu certo, então tem regfree
}
```

---

**Pareando com o regcomp**

Cada `regcomp` que devolveu `0` tem exatamente um `regfree`. Em uma função com vários pontos de saída, o `regfree` precisa estar em todos que vêm depois do `regcomp` com sucesso:

```c
int contem_numero(const char *texto)
{
    regex_t re;

    if (regcomp(&re, "[0-9]", REG_EXTENDED) != 0) {
        return -1;  // regcomp falhou, não há o que liberar
    }

    int rc = regexec(&re, texto, 0, NULL, 0);

    regfree(&re);  // libera antes de qualquer return que vem depois do regcomp
    return rc == 0;
}
```

> Esquecer o `regfree` não quebra o programa na hora, mas cada `regcomp` sem par vaza a memória do padrão. Dentro de um loop ou de uma função chamada muitas vezes, o vazamento cresce a cada chamada

---

**Trocando o padrão**

O mesmo `regex_t` pode ser reaproveitado para outro padrão, desde que o anterior seja liberado antes:

```c
regex_t re;

regcomp(&re, "pato", REG_EXTENDED);
regexec(&re, texto, 0, NULL, 0);

// regcomp(&re, "ganso", REG_EXTENDED);  // errado, perde a memória do padrão "pato"

regfree(&re);                           // libera "pato"
regcomp(&re, "ganso", REG_EXTENDED);    // agora re guarda "ganso"
regexec(&re, texto, 0, NULL, 0);

regfree(&re);
```

---

**regex_t alocado na heap**

Quando o `regex_t` fica dentro de uma struct criada com `malloc`, a liberação acontece em duas etapas e na ordem inversa da criação:

```c
typedef struct {
    regex_t re;
    int compilado;  // 1 só depois de um regcomp com sucesso
} Filtro;

Filtro *filtro = malloc(sizeof(Filtro));
filtro->compilado = (regcomp(&filtro->re, "^#", REG_EXTENDED) == 0);

// ... usa o filtro

if (filtro->compilado) {
    regfree(&filtro->re);  // primeiro a memória interna do padrão
}
free(filtro);               // depois a struct que guardava o regex_t
```

> Chamar o `free(filtro)` antes do `regfree` perde o único acesso à memória interna do padrão, que fica vazada para sempre. Guardar se o `regcomp` deu certo, como no campo `compilado`, evita chamar o `regfree` em um padrão que falhou
