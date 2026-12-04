**uart_flush_input**

> `driver/uart.h` — componente `esp_driver_uart`

O `uart_flush_input` descarta todos os bytes recebidos que estão no buffer do driver e no FIFO do hardware, usado para começar do zero depois de um erro ou antes de enviar um comando e esperar só a resposta dele

```c
#include "driver/uart.h"

esp_err_t uart_flush_input(uart_port_t uart_num);
```

- `uart_num`: a porta

---

> Devolve `ESP_OK`, ou `ESP_FAIL` se o driver não estiver instalado

---

```c
uart_flush_input(UART_NUM_2);                    // descarta lixo antigo
uart_write_bytes(UART_NUM_2, "AT\r\n", 4);
int n = uart_read_bytes(UART_NUM_2, resp, sizeof(resp), pdMS_TO_TICKS(500));   // só a resposta do AT
```

> O nome parece com o `fflush`, mas o efeito é diferente. O `fflush` envia dados pendentes, e o `uart_flush_input` apaga dados recebidos
