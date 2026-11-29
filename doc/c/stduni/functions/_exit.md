**_exit**

> `unistd.h`

O `_exit` encerra o processo na hora, entregando o código de saída para o processo pai, sem rodar nenhuma das limpezas que o `exit` da `stdlib.h` faz antes de terminar

```c
#include <unistd.h>

void _exit(int status);
```

- `status`: o código de saída. Só os 8 bits de baixo chegam ao pai, então o valor vai de `0` a `255`

- Nunca volta
- Não esvazia os buffers da `stdio.h`. O texto de um `printf` que ainda não foi escrito é perdido
- Não chama as funções registradas com `atexit`
- Os descritores abertos são fechados pelo sistema, e a memória do processo é liberada do mesmo jeito que no `exit`

```c
printf("sumiu");  // sem \n, fica no buffer
_exit(0);         // o texto nunca aparece
```

---

**exit e _exit**

| — | `exit` | `_exit` |
|---|--------|---------|
| Header | `stdlib.h` | `unistd.h` |
| Padrão | C | POSIX |
| Esvazia os buffers da `stdio.h` | sim | não |
| Chama as funções do `atexit` | sim | não |
| Fecha os descritores | sim | sim |
| Pode ser chamado em um handler de sinal | não | sim |

- O `return` do `main` faz o mesmo que o `exit` com o valor devolvido
- O `_Exit`, da `stdlib.h`, faz o mesmo que o `_exit` e faz parte do padrão C desde o C99

---

**No filho depois do fork**

O filho recebe uma cópia do buffer da `stdio.h` do pai. Se o filho sair com `exit`, ele escreve de novo o que estava pendente no pai:

```c
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>

int main(void)
{
    printf("começo ");  // fica no buffer, ainda não foi escrito

    pid_t pid = fork();

    if (pid == 0) {
        exit(0);  // o filho esvazia a cópia do buffer
    }

    waitpid(pid, NULL, 0);
    printf("fim\n");
    return 0;
}
```

```text
começo começo fim
```

Trocando o `exit(0)` do filho por `_exit(0)`, só o pai escreve o buffer:

```text
começo fim
```

- Use `_exit` no filho principalmente quando o `exec` falha, porque o filho não fez nada com a `stdio.h` e tudo que estiver no buffer é do pai (ver `exec.md`)
- As funções do `atexit` também foram copiadas para o filho, e com `exit` elas rodariam duas vezes, uma em cada processo, apagando um arquivo temporário ou fechando uma conexão do pai
- Se o filho escreveu com `printf` e quer que apareça, chame `fflush(stdout)` antes do `_exit`

---

**Dentro de um handler de sinal**

O `exit` não pode ser chamado dentro de um handler, porque ele mexe nos buffers da `stdio.h`, e o sinal pode ter chegado no meio de um `printf` que estava mexendo neles. O `_exit` é seguro ali:

```c
void ao_receber_sigsegv(int sig)
{
    (void)sig;
    const char msg[] = "falha de segmentação\n";
    write(STDERR_FILENO, msg, sizeof(msg) - 1);  // write também é seguro no handler
    _exit(139);
}
```

> O código `139` segue a convenção do shell de `128 + o número do sinal`, e `SIGSEGV` é o sinal `11` (ver `doc/c/erros_and_exceptions/ctrl_c.md`)

> Em um programa comum, sem `fork` e fora de handlers, use sempre o `exit` ou o `return` do `main`. O `_exit` existe para os casos em que as limpezas do `exit` fariam mal
