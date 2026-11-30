**pthread_mutex_init**

> `pthread.h`

O `pthread_mutex_init` inicia um mutex, preenchendo a struct com um estado válido de mutex destravado e deixando ele pronto para ser usado com `pthread_mutex_lock` e `pthread_mutex_unlock`

```c
#include <pthread.h>

int pthread_mutex_init(pthread_mutex_t *mutex, const pthread_mutexattr_t *attr);
```

- `mutex`: ponteiro para a variável do mutex a ser iniciada

- `attr`: ponteiro para uma estrutura de atributos que controla o comportamento do mutex, como seu tipo. `NULL` para usar os atributos padrão

> Devolve `0` em caso de sucesso, ou um código de erro em caso de falha (`EAGAIN` ou `ENOMEM` quando o sistema não tem recursos para criar mais um mutex)

> Declarar um `pthread_mutex_t` só reserva o espaço na memória, e o estado da trava ainda não existe. Uma variável local começa com lixo de memória, e usar um mutex nesse estado é comportamento indefinido: o programa pode travar, deixar duas threads entrarem juntas ou funcionar por sorte (ver `pthread_mutex_t.md`)

> O mutex precisa ser iniciado antes de qualquer thread usá-lo, por isso o `pthread_mutex_init` vem antes do `pthread_create`

> Iniciar de novo um mutex que já está iniciado, sem destruí-lo antes, é comportamento indefinido

> Todo mutex iniciado com sucesso deve ser pareado com um `pthread_mutex_destroy` quando não for mais necessário (ver `pthread_mutex_destroy.md`)

> Para um mutex global, existe a forma estática `pthread_mutex_t mutex = PTHREAD_MUTEX_INITIALIZER;`, que já declara a variável iniciada com os atributos padrão e dispensa o `pthread_mutex_init`. Ela só funciona na própria declaração, então um mutex criado com `malloc` ou dentro de uma struct criada em tempo de execução precisa do `pthread_mutex_init`

---

```c
pthread_mutex_t mutex;             // só reserva o espaço, ainda não é um mutex válido
pthread_mutex_init(&mutex, NULL);  // agora é um mutex destravado e pronto para uso
```

---

**Iniciando antes de criar as threads**

O `pthread_mutex_init` fica antes do primeiro `pthread_create`, e o valor devolvido é checado porque um mutex que falhou ao iniciar não pode ser usado:

```c
pthread_mutex_t mutex;

int main(void)
{
    pthread_t threads[4];

    // nenhuma thread existe ainda, então ninguém usa o mutex antes dele estar pronto
    if (pthread_mutex_init(&mutex, NULL) != 0) {
        fprintf(stderr, "falha ao iniciar o mutex\n");
        return 1;
    }

    for (int i = 0; i < 4; i++) {
        pthread_create(&threads[i], NULL, incrementar, NULL);
    }

    for (int i = 0; i < 4; i++) {
        pthread_join(threads[i], NULL);
    }

    pthread_mutex_destroy(&mutex);
    return 0;
}
```

> Se o `pthread_mutex_init` ficasse depois do `pthread_create`, uma thread poderia chamar o `pthread_mutex_lock` antes do mutex existir, já que a ordem em que as threads rodam é decidida pelo sistema operacional
