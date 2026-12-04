**xQueueSend**

> `freertos/queue.h` — componente `freertos`

O `xQueueSend` copia um item para o final da fila, esperando abrir espaço se ela estiver cheia, e acorda a task que estiver bloqueada esperando um item nessa fila

```c
#include "freertos/FreeRTOS.h"
#include "freertos/queue.h"

BaseType_t xQueueSend(QueueHandle_t xQueue,
                      const void *pvItemToQueue,
                      TickType_t xTicksToWait);
```

- `xQueue`: o handle da fila

- `pvItemToQueue`: ponteiro para o item a ser copiado. São copiados os `uxItemSize` bytes definidos no `xQueueCreate`

- `xTicksToWait`: quanto esperar se a fila estiver cheia. `0` para não esperar, `portMAX_DELAY` para esperar para sempre

---

> Devolve `pdTRUE` se o item entrou na fila, ou `errQUEUE_FULL` se ela continuou cheia até o tempo acabar

> O item é copiado. A variável original pode ser alterada logo depois

> Não pode ser usado em ISR (ver `xQueueSendFromISR.md`)

---

```c
int leitura = ler_sensor();

if (xQueueSend(fila, &leitura, pdMS_TO_TICKS(10)) != pdTRUE) {
    ESP_LOGW(TAG, "fila cheia, leitura descartada");
}
```

---

**Outras formas de enviar**

| Função | Onde o item entra |
|--------|-------------------|
| `xQueueSend` ou `xQueueSendToBack` | no final, sai por último |
| `xQueueSendToFront` | no início, sai primeiro, como um comando urgente |
| `xQueueOverwrite` | substitui o único item de uma fila de tamanho `1`, nunca espera |

```c
// fila de tamanho 1 que sempre guarda só o valor mais recente
QueueHandle_t ultima_temp = xQueueCreate(1, sizeof(float));
xQueueOverwrite(ultima_temp, &temp);
```

> Passar a variável sem `&` é um erro comum. O `xQueueSend(fila, leitura, ...)` trata o valor como um endereço e copia lixo de memória, ou aborta o chip
