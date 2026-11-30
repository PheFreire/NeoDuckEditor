**pthread_mutex_destroy**

> `pthread.h`

O `pthread_mutex_destroy` libera o que o sistema reservou para um mutex que não será mais usado

```c
#include <pthread.h>

int pthread_mutex_destroy(pthread_mutex_t *mutex);
```

- `mutex`: ponteiro para o mutex a ser destruído

> Devolve `0` em caso de sucesso, ou um código de erro em caso de falha (`EBUSY` em alguns sistemas quando o mutex ainda está travado, e `EINVAL` quando o mutex não é válido)

> Só pode ser chamado com o mutex destravado e sem nenhuma thread esperando por ele. Destruir um mutex que alguma thread ainda está travando ou tentando travar é comportamento indefinido, por isso o `pthread_mutex_destroy` vem depois do `pthread_join` de todas as threads que usam o mutex

> Depois de destruído, o mutex só pode voltar a ser usado se for iniciado de novo com `pthread_mutex_init`

> Um mutex criado com `PTHREAD_MUTEX_INITIALIZER` não precisa ser destruído, mas chamar o `pthread_mutex_destroy` nele também é válido

---

```c
pthread_mutex_destroy(&mutex);
```

---

**Destruindo depois do pthread_join**

O `main` espera todas as threads terminarem antes de destruir, garantindo que nenhuma delas ainda segura ou espera o mutex:

```c
for (int i = 0; i < NUM_THREADS; i++) {
    pthread_create(&threads[i], NULL, incrementar, NULL);
}

// depois deste for, todas as threads já terminaram
for (int i = 0; i < NUM_THREADS; i++) {
    pthread_join(threads[i], NULL);
}

// ninguém mais usa o mutex, então ele pode ser destruído
pthread_mutex_destroy(&mutex);
```

> Se o mutex estiver dentro de uma struct alocada com `malloc`, o `pthread_mutex_destroy` vem antes do `free`, porque depois do `free` a memória do mutex já não pertence mais ao programa
