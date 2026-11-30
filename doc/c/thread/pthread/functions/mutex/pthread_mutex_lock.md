**pthread_mutex_lock**

> `pthread.h`

O `pthread_mutex_lock` trava um mutex, e se ele já estiver travado por outra thread, deixa a thread chamadora parada até ele ser liberado

```c
#include <pthread.h>

int pthread_mutex_lock(pthread_mutex_t *mutex);
```

- `mutex`: ponteiro para o mutex a ser travado, já iniciado com `pthread_mutex_init` ou `PTHREAD_MUTEX_INITIALIZER` (ver `pthread_mutex_t.md`)

> Devolve `0` em caso de sucesso, ou um código de erro em caso de falha (`EINVAL` quando o mutex não é válido)

> Ele não falha quando o mutex está ocupado. A thread fica esperando dentro da chamada até o mutex ficar livre, e só então a função devolve com o mutex travado por ela

> A espera não segue ordem de chegada. Quando o mutex é liberado, o sistema operacional escolhe qual das threads paradas entra, e a primeira que chegou não é necessariamente a próxima a travar

> O mutex não sabe qual dado ele protege. É você que precisa travar o mesmo mutex em todo lugar que acessa aquele dado. Um acesso sem trava basta para a condição de corrida voltar

> Todo dado compartilhado que alguma thread escreve precisa estar protegido por um mutex. Um mesmo mutex pode proteger vários dados que mudam juntos, e um dado que só é lido depois que as threads foram criadas não precisa de mutex

> Mantenha a seção crítica pequena. Enquanto uma thread segura o mutex, as outras ficam paradas, e o programa perde o ganho de rodar em paralelo

> A mesma thread travar de novo um mutex que ela já segura é comportamento indefinido com os atributos padrão, e na prática costuma deixar a thread esperando por ela mesma para sempre (deadlock)

---

```c
pthread_mutex_lock(&mutex);    // trava. Se outra thread já travou, espera aqui até ela destravar
contador++;                    // seção crítica, só uma thread por vez passa por aqui
pthread_mutex_unlock(&mutex);  // destrava e libera uma das threads que estavam esperando
```

---

**Seção crítica pequena**

Fazendo o trabalho demorado fora do mutex e travando só no momento de mexer no dado compartilhado:

```c
void *processar(void *arg)
{
    int *numeros = arg;

    // cálculo feito só com variáveis locais, não precisa de trava
    long soma_local = 0;
    for (int i = 0; i < 1000000; i++) {
        soma_local += numeros[i % 100];
    }

    // só o acesso a soma_total, que é global, fica dentro do mutex
    pthread_mutex_lock(&mutex);
    soma_total += soma_local;
    pthread_mutex_unlock(&mutex);

    return NULL;
}
```

> Se o `lock` estivesse antes do `for`, cada thread seguraria o mutex durante o cálculo inteiro e as outras ficariam paradas, rodando uma de cada vez como se o programa não tivesse threads
