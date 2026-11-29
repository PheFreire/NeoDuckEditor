**getpid e getppid**

> `unistd.h`

O `getpid` devolve o número que identifica o processo atual, o PID, e o `getppid` devolve o PID do processo pai, aquele que criou o atual com `fork`

```c
#include <unistd.h>

pid_t getpid(void);
pid_t getppid(void);
```

- Não recebem parâmetros
- Nunca falham e não mexem no `errno`
- O `pid_t` é um inteiro com sinal. Para mostrar com `printf`, use `%d` com cast para `int`, ou `%ld` com cast para `long`
- O PID é único entre os processos rodando agora, mas é reaproveitado depois que um processo termina

```c
printf("eu sou o %d, filho do %d\n", (int)getpid(), (int)getppid());
```

```text
eu sou o 51230, filho do 49817
```

> Rodando pelo terminal, o pai do programa é o shell. Dá para conferir com `echo $$`, que mostra o PID do shell atual

---

**Identificando pai e filho depois do fork**

```c
#include <stdio.h>
#include <sys/wait.h>
#include <unistd.h>

int main(void)
{
    printf("antes do fork: pid %d\n", (int)getpid());
    fflush(stdout);

    pid_t pid = fork();

    if (pid == 0) {
        printf("filho: pid %d, pai %d\n", (int)getpid(), (int)getppid());
        _exit(0);
    }

    waitpid(pid, NULL, 0);
    printf("pai: pid %d, filho %d\n", (int)getpid(), (int)pid);
    return 0;
}
```

```text
antes do fork: pid 7310
filho: pid 7311, pai 7310
pai: pid 7310, filho 7311
```

- O filho não precisa guardar o próprio PID, ele pode chamar o `getpid` quando quiser. Já o pai só sabe o PID do filho pelo valor devolvido pelo `fork`
- O `printf` do filho termina em `\n` e a saída é o terminal, então já foi escrito antes do `_exit`. Com a saída redirecionada ele se perderia, e o filho precisaria de um `fflush(stdout)` antes (ver `_exit.md`)

---

**Quando o pai morre antes**

Se o pai termina enquanto o filho ainda roda, o filho é adotado por outro processo, e o `getppid` passa a devolver um número diferente:

```c
pid_t pid = fork();

if (pid == 0) {
    sleep(1);                            // dá tempo do pai terminar
    printf("novo pai: %d\n", (int)getppid());  // 1, ou o PID de quem adotou
    _exit(0);
}

return 0;  // o pai termina na hora
```

- O processo que adota é o `1` (o primeiro processo do sistema) ou outro marcado para isso, como o gerenciador da sessão gráfica
- Conferir se o `getppid` mudou é uma forma simples de o filho descobrir que o pai morreu

---

**Usando o PID em nomes de arquivo**

Como dois processos rodando ao mesmo tempo nunca têm o mesmo PID, ele é usado para separar arquivos de cada execução:

```c
char nome[64];
snprintf(nome, sizeof(nome), "/tmp/programa.%d.log", (int)getpid());
```

> Para arquivos temporários, isso não basta para ser seguro, porque outro programa pode adivinhar o nome e criar o arquivo antes. Prefira o `mkstemp`, da `stdlib.h`, que escolhe um nome livre e já abre o arquivo

> Cada thread tem o mesmo PID do processo. O `getpid` não serve para diferenciar threads, para isso existe o `pthread_self` (ver `doc/c/thread/pthread/functions/pthread_self.md`)
