**xQueueSendFromISR**

> `freertos/queue.h` — componente `freertos`

O `xQueueSendFromISR` é a versão do `xQueueSend` para usar dentro de uma interrupção, copiando o item para a fila sem nunca esperar e avisando se a cópia acordou uma task de prioridade maior que a interrompida

```c
#include "freertos/FreeRTOS.h"
#include "freertos/queue.h"

BaseType_t xQueueSendFromISR(QueueHandle_t xQueue,
                             const void *pvItemToQueue,
                             BaseType_t *pxHigherPriorityTaskWoken);
```

- `xQueue`: o handle da fila

- `pvItemToQueue`: ponteiro para o item a ser copiado

- `pxHigherPriorityTaskWoken`: ponteiro para uma variável iniciada com `pdFALSE`. Vira `pdTRUE` se uma task mais prioritária acordou. Pode ser `NULL`

---

> Devolve `pdTRUE` se o item entrou, ou `errQUEUE_FULL` se a fila estava cheia. Nunca espera

> Com a fila cheia o item é perdido. Dimensione a fila para aguentar uma rajada de interrupções

---

```c
static QueueHandle_t fila_pulsos;

static void IRAM_ATTR isr_sensor(void *arg)
{
    int64_t agora = esp_timer_get_time();
    BaseType_t acordou = pdFALSE;

    xQueueSendFromISR(fila_pulsos, &agora, &acordou);

    if (acordou) {
        portYIELD_FROM_ISR();
    }
}
```

> As regras do `pxHigherPriorityTaskWoken` e do `portYIELD_FROM_ISR` são as mesmas para todas as funções `FromISR` (ver `../from-isr.md`)
