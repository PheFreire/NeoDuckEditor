**sysconf**

> `unistd.h`

O `sysconf` consulta, com o programa já rodando, limites e características do sistema que podem mudar de uma máquina para outra, como o número de processadores, o tamanho da página de memória e quantos arquivos um processo pode ter abertos

> Alguns desses valores existem como macros na `limits.h`, mas uma macro é fixada na hora da compilação. O mesmo executável pode rodar em uma máquina com 4 processadores e em outra com 64, e só o `sysconf` responde o valor da máquina onde ele está rodando agora

```c
#include <unistd.h>

long sysconf(int name);
```

- `name`: qual valor consultar, uma das constantes `_SC_*`

- Devolve o valor pedido
- Devolve `-1` sem mudar o `errno` quando o sistema não tem limite para aquele valor
- Devolve `-1` com `errno` igual a `EINVAL` quando o `name` não é conhecido pelo sistema

---

**Valores mais usados**

| Constante | O que devolve |
|-----------|---------------|
| `_SC_NPROCESSORS_ONLN` | processadores disponíveis agora |
| `_SC_NPROCESSORS_CONF` | processadores que o sistema tem, inclusive os desligados |
| `_SC_PAGESIZE` | tamanho de uma página de memória, em bytes |
| `_SC_OPEN_MAX` | máximo de descritores abertos ao mesmo tempo no processo |
| `_SC_CHILD_MAX` | máximo de processos do mesmo usuário rodando ao mesmo tempo |
| `_SC_CLK_TCK` | quantos *ticks* do relógio cabem em um segundo, usado pelo `times` |
| `_SC_ARG_MAX` | tamanho máximo dos argumentos e do ambiente passados a um `exec` |
| `_SC_LINE_MAX` | tamanho máximo de uma linha para as ferramentas de texto do sistema |

> O `_SC_NPROCESSORS_ONLN` e o `_SC_NPROCESSORS_CONF` não fazem parte do POSIX, mas existem no Linux e no macOS

```c
#include <stdio.h>
#include <unistd.h>

int main(void)
{
    printf("processadores: %ld\n", sysconf(_SC_NPROCESSORS_ONLN));
    printf("página:        %ld bytes\n", sysconf(_SC_PAGESIZE));
    printf("fd abertos:    %ld\n", sysconf(_SC_OPEN_MAX));
    return 0;
}
```

```text
processadores: 8
página:        16384 bytes
fd abertos:    256
```

- A página de `16384` bytes é a de um Mac com processador Apple. Em máquinas x86 costuma ser `4096`

---

**Diferenciando "sem limite" de erro**

Como o `-1` serve para os dois casos, zere o `errno` antes e confira depois:

```c
#include <errno.h>

errno = 0;
long valor = sysconf(_SC_CHILD_MAX);

if (valor == -1) {
    if (errno == 0) {
        printf("sem limite\n");
    } else {
        perror("sysconf");  // o sistema não conhece esse nome
    }
}
```

---

**Uma thread por processador**

Criando tantas threads quanto processadores disponíveis, em vez de fixar um número no código:

```c
#include <pthread.h>
#include <stdlib.h>
#include <unistd.h>

long n = sysconf(_SC_NPROCESSORS_ONLN);
if (n < 1) {
    n = 1;  // se a consulta falhar, usa pelo menos uma
}

pthread_t *threads = malloc(n * sizeof(pthread_t));

for (long i = 0; i < n; i++) {
    pthread_create(&threads[i], NULL, trabalhar, NULL);
}
```

> O `_SC_OPEN_MAX` é o limite atual do processo, que pode ser mudado com o comando `ulimit -n` antes de rodar o programa, ou com o `setrlimit`, da `sys/resource.h`, de dentro dele

> Para limites que dependem de um arquivo ou diretório, como o tamanho máximo de um nome dentro dele, existe o `pathconf`, também da `unistd.h`, que recebe um caminho além do nome
