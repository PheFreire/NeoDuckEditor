**rmt_receive**

> `driver/rmt_rx.h` — componente `esp_driver_rmt`

O `rmt_receive` arma um canal de RX para gravar a próxima sequência de pulsos que chegar no pino, escrevendo os símbolos no buffer passado, e volta na hora, sem esperar, avisando o fim da recepção pelo callback `on_recv_done`

```c
#include "driver/rmt_rx.h"

esp_err_t rmt_receive(rmt_channel_handle_t rx_channel, void *buffer, size_t buffer_size,
                      const rmt_receive_config_t *config);
```

- `rx_channel`: o canal de RX, já habilitado

- `buffer`: array de `rmt_symbol_word_t` onde os símbolos são gravados

- `buffer_size`: o tamanho do buffer em **bytes**, `sizeof` do array

- `config`: os limites de tempo que separam ruído, pulso e fim de quadro

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG` com limites fora do permitido, ou `ESP_ERR_INVALID_STATE` com o canal desabilitado ou com outra recepção já armada

> Grava **uma** sequência e para. Para receber o próximo quadro, chame o `rmt_receive` de novo

> O buffer precisa continuar válido até o callback ser chamado. Os símbolos recebidos ficam nele, e o callback recebe um ponteiro para dentro dele

---

**Campos da configuração**

| Campo | O que define |
|-------|--------------|
| `signal_range_min_ns` | pulsos mais curtos que isso são ignorados como ruído. No ESP32, no máximo cerca de `3000 ns` |
| `signal_range_max_ns` | um nível parado por mais tempo que isso encerra a recepção |

```text
sinal NEC, com signal_range_max_ns = 12 ms

▁▁▁▁▁▁▁▁▁▔▔▔▔▔ ▁▔ ▁▔▔▔ ▁▔ ... ▁▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔
  9 ms   4.5 ms   bits             alto por mais de 12 ms  →  fim
```

- O maior pulso do protocolo precisa ser **menor** que o `signal_range_max_ns`, senão a recepção termina no meio do quadro

- O `signal_range_max_ns` não pode passar do maior tempo que um símbolo representa, cerca de `32 ms` com `resolution_hz` de `1000000`

---

**Laço de recepção**

O padrão é armar a recepção, esperar o callback por uma fila e armar de novo:

```c
static QueueHandle_t fila_rx;

static bool ao_receber(rmt_channel_handle_t canal, const rmt_rx_done_event_data_t *dados, void *ctx)
{
    BaseType_t acordou = pdFALSE;
    xQueueSendFromISR(fila_rx, dados, &acordou);
    return acordou == pdTRUE;
}

static void tarefa_ir(void *arg)
{
    rmt_channel_handle_t rx = arg;
    static rmt_symbol_word_t simbolos[64];
    rmt_receive_config_t cfg = {
        .signal_range_min_ns = 1250,
        .signal_range_max_ns = 12000000,
    };

    while (1) {
        ESP_ERROR_CHECK(rmt_receive(rx, simbolos, sizeof(simbolos), &cfg));

        rmt_rx_done_event_data_t r;
        xQueueReceive(fila_rx, &r, portMAX_DELAY);

        for (size_t i = 0; i < r.num_symbols; i++) {
            ESP_LOGI(TAG, "%d por %u us, %d por %u us",
                     r.received_symbols[i].level0, r.received_symbols[i].duration0,
                     r.received_symbols[i].level1, r.received_symbols[i].duration1);
        }
    }
}
```

- O `rmt_rx_done_event_data_t` tem `received_symbols`, ponteiro para os símbolos gravados no buffer, e `num_symbols`, quantos são

- Imprimir os símbolos crus é o primeiro passo para entender um protocolo desconhecido

---

**Esperando com tempo limite**

Quando o sinal pode não chegar, como um sensor desligado, espere a fila com tempo limite e desarme o canal:

```c
if (xQueueReceive(fila_rx, &r, pdMS_TO_TICKS(100)) != pdTRUE) {
    // nenhum quadro em 100 ms, a recepção continua armada
    rmt_disable(rx);   // cancela a recepção pendente
    rmt_enable(rx);    // pronto para o próximo rmt_receive
}
```

> Chamar o `rmt_receive` de novo com uma recepção ainda armada devolve `ESP_ERR_INVALID_STATE`. O `rmt_disable` seguido do `rmt_enable` cancela a recepção pendente
