**xTaskNotifyGive**

> `freertos/task.h` — componente `freertos`

O `xTaskNotifyGive` incrementa o contador de notificação de uma task, acordando ela se estiver esperando no `ulTaskNotifyTake`, funcionando como um semáforo embutido na própria task sem precisar criar nenhum objeto

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"

BaseType_t xTaskNotifyGive(TaskHandle_t xTaskToNotify);
void vTaskNotifyGiveFromISR(TaskHandle_t xTaskToNotify, BaseType_t *pxHigherPriorityTaskWoken);
```

- `xTaskToNotify`: o handle da task que vai ser notificada

- `pxHigherPriorityTaskWoken`: na versão de ISR, vira `pdTRUE` se a task acordada tem prioridade maior que a interrompida (ver `../from-isr.md`)

---

> O `xTaskNotifyGive` sempre devolve `pdPASS`

> Notificar várias vezes antes da task consumir acumula no contador

---

```c
static TaskHandle_t handle_envio;

static void tarefa_envio(void *arg)
{
    while (1) {
        ulTaskNotifyTake(pdTRUE, portMAX_DELAY);
        enviar_dados();
    }
}

static void tarefa_coleta(void *arg)
{
    while (1) {
        coletar();
        xTaskNotifyGive(handle_envio);   // avisa que tem dado novo
        vTaskDelay(pdMS_TO_TICKS(1000));
    }
}

void app_main(void)
{
    xTaskCreate(tarefa_envio, "envio", 4096, NULL, 5, &handle_envio);   // guarda o handle
    xTaskCreate(tarefa_coleta, "coleta", 3072, NULL, 5, NULL);
}
```

> Crie a task que recebe antes da que notifica. Notificar com um handle ainda `NULL` faz o chip abortar
