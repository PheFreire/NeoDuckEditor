**pthread_mutex_t**

> `pthread.h`

O `pthread_mutex_t` é o tipo que representa um mutex, a trava que só uma thread consegue segurar por vez e que protege a seção crítica contra condições de corrida

> Um mutex não é só uma variável de sim ou não. Ele é uma struct que guarda o estado da trava: se está travada, qual thread a segura e quais threads estão esperando por ela

```c
typedef /* struct definida pelo sistema */ pthread_mutex_t;
```

- É um tipo opaco. O conteúdo da struct muda de sistema para sistema, então nunca leia ou altere os campos dela diretamente, use só as funções `pthread_mutex_*`

- Todas as funções recebem o mutex por ponteiro (`&mutex`), porque elas precisam alterar o estado guardado dentro da struct

- O mutex precisa estar em uma memória que todas as threads enxergam, como uma variável global, um `malloc` ou uma struct compartilhada passada pelo `arg` do `pthread_create`

> Nunca copie um `pthread_mutex_t`. A cópia é uma outra struct, com outro estado, e travar a cópia não protege nada que o original protege. Usar a cópia em qualquer função `pthread_mutex_*` é comportamento indefinido

> Um mutex declarado como variável local dentro da função da thread não serve para nada. Cada thread tem a própria pilha, então cada uma ganharia o seu próprio mutex e nenhuma esperaria pela outra

---

```c
pthread_mutex_t mutex;             // só reserva o espaço, ainda não é um mutex válido
pthread_mutex_init(&mutex, NULL);  // agora é um mutex destravado e pronto para uso
```

---

**Por que o mutex precisa ser iniciado**

Declarar a variável só reserva o espaço na memória, e o estado da trava ainda não existe

- Uma variável local começa com lixo de memória. Usar um mutex nesse estado é comportamento indefinido, e o programa pode travar, deixar duas threads entrarem juntas ou funcionar por sorte

- O `pthread_mutex_init` preenche a struct com um estado válido de mutex destravado e aplica os atributos pedidos (`NULL` usa os atributos padrão)

- O mutex precisa ser iniciado antes de qualquer thread usá-lo, por isso o `pthread_mutex_init` vem antes do `pthread_create`

- Depois que todas as threads terminaram, o `pthread_mutex_destroy` libera o que o sistema reservou para o mutex. Ele só pode ser chamado com o mutex destravado e sem ninguém esperando por ele, por isso vem depois do `pthread_join`

Para um mutex global, existe a forma estática, que já declara a variável iniciada com os atributos padrão:

```c
pthread_mutex_t mutex = PTHREAD_MUTEX_INITIALIZER;  // dispensa o pthread_mutex_init
```

> O `PTHREAD_MUTEX_INITIALIZER` só funciona na própria declaração. Para um mutex alocado com `malloc` ou que fica dentro de uma struct criada em tempo de execução, use o `pthread_mutex_init` (ver `pthread_mutex_init.md`)

---

**Ciclo de vida de um mutex**

A ordem das chamadas ao longo do programa, do mutex ser iniciado até ser destruído:

```c
pthread_mutex_t mutex;  // global, visível para todas as threads

int main(void)
{
    pthread_t t1, t2;

    // 1. inicia antes de qualquer thread existir
    pthread_mutex_init(&mutex, NULL);

    // 2. as threads usam pthread_mutex_lock e pthread_mutex_unlock
    pthread_create(&t1, NULL, incrementar, NULL);
    pthread_create(&t2, NULL, incrementar, NULL);

    // 3. espera todas terminarem, ninguém mais segura o mutex
    pthread_join(t1, NULL);
    pthread_join(t2, NULL);

    // 4. só agora pode destruir
    pthread_mutex_destroy(&mutex);
    return 0;
}
```

```text
pthread_mutex_init  →  pthread_create  →  lock e unlock nas threads  →  pthread_join  →  pthread_mutex_destroy
```

> Destruir o mutex antes do `pthread_join` é comportamento indefinido, porque alguma thread ainda pode estar travando ou esperando por ele (ver `pthread_mutex_destroy.md`)
