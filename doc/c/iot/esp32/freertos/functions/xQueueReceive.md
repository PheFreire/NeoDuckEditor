**xQueueReceive**

> `freertos/queue.h` — componente `freertos`

O `xQueueReceive` retira o primeiro item da fila e copia para uma variável do programa, bloqueando a task enquanto a fila estiver vazia até chegar um item ou o tempo de espera acabar

```c
#include "freertos/FreeRTOS.h"
#include "freertos/queue.h"

BaseType_t xQueueReceive(QueueHandle_t xQueue,
                         void *pvBuffer,
                         TickType_t xTicksToWait);
```

- `xQueue`: o handle da fila

- `pvBuffer`: ponteiro para onde o item vai ser copiado, com pelo menos `uxItemSize` bytes

- `xTicksToWait`: quanto esperar com a fila vazia. `0` para não esperar, `portMAX_DELAY` para esperar para sempre

---

> Devolve `pdTRUE` se recebeu um item, ou `pdFALSE` se o tempo acabou com a fila vazia

> Com `pdFALSE`, o conteúdo de `pvBuffer` não muda. Não use o valor sem testar o retorno

> Enquanto espera, a task fica bloqueada e não gasta CPU

---

```c
static void tarefa_comandos(void *arg)
{
    Mensagem m;

    while (1) {
        if (xQueueReceive(fila, &m, portMAX_DELAY) == pdTRUE) {
            switch (m.comando) {
            case 1: ligar_motor(m.valor); break;
            case 2: desligar_motor(); break;
            }
        }
    }
}
```

---

**Esperar com tempo limite**

```c
if (xQueueReceive(fila, &m, pdMS_TO_TICKS(5000)) == pdFALSE) {
    ESP_LOGW(TAG, "nenhum comando em 5 s, entrando em modo de espera");
}
```

> Para olhar o próximo item sem tirá-lo da fila, use o `xQueuePeek`. Para saber quantos itens tem, use o `uxQueueMessagesWaiting`
