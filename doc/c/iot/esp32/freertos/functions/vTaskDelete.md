**vTaskDelete**

> `freertos/task.h` — componente `freertos`

O `vTaskDelete` apaga uma task, tirando ela do escalonador e liberando a pilha e a estrutura de controle, e é a única forma correta de uma task terminar

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"

void vTaskDelete(TaskHandle_t xTaskToDelete);
```

- `xTaskToDelete`: o handle da task a apagar, ou `NULL` para apagar a própria task que chamou

---

> Não devolve nada. Com `NULL`, nenhuma linha depois dele roda

> Quando uma task apaga a si mesma, a memória é liberada depois pela task de ociosidade

> A task é apagada onde estiver. Mutex que ela segurava continua preso e memória que ela alocou não é liberada

---

```c
static void tarefa_configurar(void *arg)
{
    configurar_sensor();       // trabalho que só precisa rodar uma vez
    ESP_LOGI(TAG, "configurado");
    vTaskDelete(NULL);         // termina a task, no lugar do return
}
```

---

**Pedindo para outra task parar**

Apagar outra task de fora pode deixar um mutex preso ou memória vazada. O mais seguro é pedir para ela terminar sozinha:

```c
static volatile bool parar = false;

static void tarefa(void *arg)
{
    char *buffer = malloc(512);
    while (!parar) {
        trabalhar(buffer);
        vTaskDelay(pdMS_TO_TICKS(100));
    }
    free(buffer);       // limpa antes de sair
    vTaskDelete(NULL);
}

// em outra task
parar = true;
```

> Chegar no fim da função de uma task sem `vTaskDelete` faz o chip abortar com `Task ... should not return, Aborting now!`
