**uart_driver_install**

> `driver/uart.h` — componente `esp_driver_uart`

O `uart_driver_install` instala o driver de uma porta UART, alocando os buffers de envio e recebimento na heap e a interrupção que move os bytes entre o hardware e esses buffers, e é obrigatório antes de enviar ou receber com as funções do driver

```c
#include "driver/uart.h"

esp_err_t uart_driver_install(uart_port_t uart_num,
                              int rx_buffer_size,
                              int tx_buffer_size,
                              int queue_size,
                              QueueHandle_t *uart_queue,
                              int intr_alloc_flags);
```

- `uart_num`: a porta, `UART_NUM_0`, `UART_NUM_1` ou `UART_NUM_2`

- `rx_buffer_size`: o tamanho do buffer de recebimento, maior que 128

- `tx_buffer_size`: o tamanho do buffer de envio. `0` para não ter buffer, e o `uart_write_bytes` espera os bytes saírem

- `queue_size`: o tamanho de uma fila de eventos da UART. `0` para não criar

- `uart_queue`: onde gravar o handle da fila de eventos. `NULL` se `queue_size` for `0`

- `intr_alloc_flags`: opções de alocação da interrupção. `0` para o padrão

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG` para tamanhos inválidos, ou `ESP_FAIL` se o driver já estiver instalado

> Um `rx_buffer_size` de 128 ou menos faz a instalação falhar

---

```c
ESP_ERROR_CHECK(uart_driver_install(UART_NUM_2, 2048, 0, 0, NULL, 0));
```

---

**Fila de eventos**

Com `queue_size` maior que `0`, o driver avisa por uma fila do FreeRTOS quando dados chegam, quando o buffer enche ou quando há erro de paridade:

```c
static QueueHandle_t fila_uart;

uart_driver_install(UART_NUM_2, 2048, 0, 20, &fila_uart, 0);

static void tarefa_uart(void *arg)
{
    uart_event_t evento;
    uint8_t buffer[256];

    while (1) {
        if (xQueueReceive(fila_uart, &evento, portMAX_DELAY)) {
            switch (evento.type) {
            case UART_DATA:
                uart_read_bytes(UART_NUM_2, buffer, evento.size, 0);
                break;
            case UART_FIFO_OVF:
            case UART_BUFFER_FULL:
                ESP_LOGW(TAG, "dados perdidos, limpando");
                uart_flush_input(UART_NUM_2);
                xQueueReset(fila_uart);
                break;
            default:
                break;
            }
        }
    }
}
```

> Dimensione o `rx_buffer_size` pelo pior caso: quantos bytes chegam enquanto a task que lê está ocupada. Em 115200 baud chegam cerca de 11 KB por segundo
