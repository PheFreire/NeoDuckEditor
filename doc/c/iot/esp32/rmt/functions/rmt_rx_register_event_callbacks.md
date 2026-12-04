**rmt_rx_register_event_callbacks**

> `driver/rmt_rx.h` — componente `esp_driver_rmt`

O `rmt_rx_register_event_callbacks` registra a função que o driver chama, dentro de uma interrupção, quando uma recepção armada pelo `rmt_receive` termina, entregando os símbolos gravados e um ponteiro de contexto escolhido pelo programa

```c
#include "driver/rmt_rx.h"

esp_err_t rmt_rx_register_event_callbacks(rmt_channel_handle_t rx_channel,
                                          const rmt_rx_event_callbacks_t *cbs,
                                          void *user_data);

typedef bool (*rmt_rx_done_callback_t)(rmt_channel_handle_t rx_chan,
                                       const rmt_rx_done_event_data_t *edata,
                                       void *user_ctx);
```

- `rx_channel`: o canal de RX, ainda desabilitado

- `cbs`: struct com o campo `on_recv_done`, a função chamada no fim de cada recepção

- `user_data`: ponteiro passado como `user_ctx` em toda chamada do callback, normalmente uma fila

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, ou `ESP_ERR_INVALID_STATE` com o canal já habilitado

> O callback devolve `true` quando acordou uma task de prioridade maior, para o driver fazer a troca de task ao sair da interrupção. É o valor do `pxHigherPriorityTaskWoken` das funções `FromISR`

> Roda dentro de uma interrupção: sem espera, sem `ESP_LOGx`, sem `printf`, só funções `FromISR` (ver `../../freertos/from-isr.md`)

---

```c
static bool ao_receber(rmt_channel_handle_t canal, const rmt_rx_done_event_data_t *dados, void *ctx)
{
    QueueHandle_t fila = ctx;
    BaseType_t acordou = pdFALSE;
    xQueueSendFromISR(fila, dados, &acordou);   // copia num_symbols e o ponteiro dos símbolos
    return acordou == pdTRUE;
}

QueueHandle_t fila = xQueueCreate(1, sizeof(rmt_rx_done_event_data_t));
rmt_rx_event_callbacks_t cbs = { .on_recv_done = ao_receber };
ESP_ERROR_CHECK(rmt_rx_register_event_callbacks(rx, &cbs, fila));
ESP_ERROR_CHECK(rmt_enable(rx));
```

- A fila guarda uma cópia do `rmt_rx_done_event_data_t`, que é pequeno: o ponteiro para os símbolos e a quantidade. Os símbolos continuam no buffer do `rmt_receive`

- A task lê os símbolos pelo ponteiro antes de chamar o `rmt_receive` de novo, que vai sobrescrever o buffer

> O `edata` só é válido durante o callback. Guardar o ponteiro `edata` para usar depois é erro, copie o conteúdo, como o `xQueueSendFromISR` faz
