**fork**

> `unistd.h`

O `fork` cria um novo processo, o filho, que é uma cópia do processo que chamou, o pai, e a partir daí os dois continuam rodando o mesmo código, logo depois do `fork`, ao mesmo tempo

> Um processo é um programa rodando, com a sua própria memória, os seus descritores abertos e um número que o identifica, o PID. O `fork` é a única forma de criar um processo no POSIX. Até o shell, para rodar um comando, primeiro faz um `fork` e depois troca o programa do filho com o `exec` (ver `exec.md`)

```c
#include <unistd.h>

pid_t fork(void);
```

- Devolve **duas vezes**, uma em cada processo:
	- no filho, devolve `0`
	- no pai, devolve o PID do filho, sempre maior que `0`
- Devolve `-1` só no pai, quando o filho não pôde ser criado, com o motivo no `errno` (`EAGAIN` quando o limite de processos foi atingido)
- O filho recebe uma cópia de toda a memória do pai: variáveis, heap e pilha. Depois do `fork`, mudar uma variável em um processo não muda no outro
- Os descritores abertos são compartilhados. O filho recebe cópias que apontam para os mesmos arquivos e pipes, com a mesma posição de leitura e escrita
- A ordem em que pai e filho rodam depois do `fork` é decidida pelo sistema e muda a cada execução

```c
pid_t pid = fork();

if (pid == -1) {
    perror("fork");  // nenhum processo foi criado
} else if (pid == 0) {
    // só o filho passa aqui
} else {
    // só o pai passa aqui, e pid é o número do filho
}
```

---

**Pai e filho com memórias separadas**

```c
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>

int main(void)
{
    int contador = 10;

    pid_t pid = fork();

    if (pid == 0) {
        contador++;  // muda só a cópia do filho
        printf("filho  (pid %d): contador = %d\n", getpid(), contador);
        exit(0);
    }

    waitpid(pid, NULL, 0);  // espera o filho antes de mostrar
    printf("pai    (pid %d): contador = %d\n", getpid(), contador);
    return 0;
}
```

```text
filho  (pid 4822): contador = 11
pai    (pid 4821): contador = 10
```

> A cópia da memória não é feita de verdade na hora do `fork`. Os dois processos usam as mesmas páginas de memória até um deles escrever, e só a página escrita é copiada (*copy on write*). Por isso o `fork` é rápido mesmo em processos grandes

---

**Esperando o filho**

Quando um filho termina, o sistema guarda o código de saída dele até o pai buscar. Enquanto o pai não busca, o filho continua na tabela de processos como **zumbi**

O `waitpid`, da `sys/wait.h`, espera o filho terminar, busca o código de saída e tira o zumbi da tabela:

```c
#include <sys/wait.h>

int status;
waitpid(pid, &status, 0);  // bloqueia até o filho terminar

if (WIFEXITED(status)) {
    printf("saiu com %d\n", WEXITSTATUS(status));  // o valor passado ao exit
} else if (WIFSIGNALED(status)) {
    printf("morto pelo sinal %d\n", WTERMSIG(status));
}
```

- Todo filho criado deveria receber um `waitpid` do pai, do mesmo jeito que toda thread joinable recebe um `pthread_join`
- Se o pai termina antes do filho, o filho é adotado pelo processo `1` (ou por outro processo do sistema marcado para isso), que faz o `waitpid` por ele

---

**O printf que aparece duas vezes**

O buffer da `stdio.h` também faz parte da memória copiada. Um texto que ainda não foi escrito na hora do `fork` é escrito pelos dois processos:

```c
printf("antes do fork");  // sem \n, fica no buffer
fork();
printf("\n");
```

```text
antes do fork
antes do fork
```

- Chame `fflush(stdout)` antes do `fork` sempre que tiver algo pendente no buffer
- Mesmo com `\n`, isso acontece quando a saída está redirecionada para um arquivo ou pipe, porque nesse caso o buffer só é esvaziado quando enche
- Um filho que não vai usar a `stdio.h` deve sair com `_exit` em vez de `exit`, para não escrever de novo o buffer herdado do pai (ver `_exit.md`)

---

**fork em um laço**

Cada `fork` dentro de um laço é feito também pelos filhos que já foram criados, se eles não saírem do laço:

```c
for (int i = 0; i < 3; i++) {
    fork();  // 1, 2, 4 e no fim 8 processos rodando
}
```

Criando exatamente 3 filhos, fazendo cada filho sair antes da próxima volta:

```c
for (int i = 0; i < 3; i++) {
    pid_t pid = fork();

    if (pid == 0) {
        printf("filho %d\n", i);
        exit(0);  // o filho não volta para o laço
    }
}

for (int i = 0; i < 3; i++) {
    wait(NULL);  // espera um filho qualquer, três vezes
}
```

> Em um programa com threads, o filho recebe só a thread que chamou o `fork`. Se outra thread estava segurando um mutex naquela hora, ele continua travado no filho para sempre. Nesses programas, o filho deve chamar só o `exec` ou o `_exit` logo depois do `fork`

> O `fork` não existe no Windows. Lá um processo novo é criado direto com outro programa, pelo `CreateProcess`, da `windows.h`
