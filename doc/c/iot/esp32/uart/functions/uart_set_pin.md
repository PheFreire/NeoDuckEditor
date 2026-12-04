**uart_set_pin**

> `driver/uart.h` — componente `esp_driver_uart`

O `uart_set_pin` escolhe quais GPIO a porta UART usa para TX, RX e, se houver controle de fluxo, RTS e CTS, aproveitando a matriz interna do ESP32 que liga qualquer periférico a quase qualquer pino

```c
#include "driver/uart.h"

esp_err_t uart_set_pin(uart_port_t uart_num, int tx_io_num, int rx_io_num,
                       int rts_io_num, int cts_io_num);
```

- `uart_num`: a porta

- `tx_io_num`, `rx_io_num`, `rts_io_num`, `cts_io_num`: os GPIO, ou `UART_PIN_NO_CHANGE` para manter o atual

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` se um pino não puder ter essa função, como TX em um pino só de entrada

---

```c
// TX no 17, RX no 16, sem RTS e CTS
ESP_ERROR_CHECK(uart_set_pin(UART_NUM_2, 17, 16, UART_PIN_NO_CHANGE, UART_PIN_NO_CHANGE));
```

> A `UART_NUM_1` tem como padrão os pinos `9` e `10`, que são da flash. Sem o `uart_set_pin`, usar essa porta trava o chip (ver `../../concepts/pinout.md`)
