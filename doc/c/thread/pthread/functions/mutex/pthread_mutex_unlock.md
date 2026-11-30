**pthread_mutex_unlock**

> `pthread.h`

O `pthread_mutex_unlock` destrava um mutex que a própria thread travou, permitindo que uma das threads que estavam esperando por ele consiga travá-lo

```c
#include <pthread.h>

int pthread_mutex_unlock(pthread_mutex_t *mutex);
```

- `mutex`: ponteiro para o mutex a ser destravado

> Devolve `0` em caso de sucesso, ou um código de erro em caso de falha (`EINVAL` quando o mutex não é válido)

> Quem travou é quem destrava. Deve ser chamado pela mesma thread que executou o `pthread_mutex_lock` correspondente. Destravar um mutex a partir de outra thread, ou destravar um mutex que não está travado, é comportamento indefinido

> Esquecer o `pthread_mutex_unlock` deixa o mutex travado para sempre, e todas as outras threads que tentarem travá-lo ficam esperando sem nunca sair do `pthread_mutex_lock` (deadlock)

> Depois de destravado, não há garantia de qual thread em espera (se houver alguma) vai conseguir travá-lo em seguida. Quem escolhe é o sistema operacional

---

```c
pthread_mutex_lock(&mutex);
contador++;
pthread_mutex_unlock(&mutex);  // destrava e libera uma das threads que estavam esperando
```

---

**Destravando em todo caminho de saída**

Quando a seção crítica tem um `return` no meio, cada saída precisa destravar o mutex antes:

```c
int retirar(int valor)
{
    pthread_mutex_lock(&mutex);

    if (saldo < valor) {
        // sem este unlock o mutex ficaria travado e as outras threads parariam para sempre
        pthread_mutex_unlock(&mutex);
        return -1;
    }

    saldo -= valor;
    pthread_mutex_unlock(&mutex);
    return 0;
}
```

> Um caminho de saída esquecido é a forma mais comum de deadlock com um único mutex. O programa funciona até o dia em que aquele `if` é verdadeiro, e a partir daí todas as threads que usam o mutex travam
