**uart_get_buffered_data_len**

> `driver/uart.h` — componente `esp_driver_uart`

O `uart_get_buffered_data_len` informa quantos bytes já recebidos estão esperando no buffer do driver, sem retirá-los, permitindo ler exatamente o que chegou

```c
#include "driver/uart.h"

esp_err_t uart_get_buffered_data_len(uart_port_t uart_num, size_t *size);
```

- `uart_num`: a porta

- `size`: onde gravar a quantidade de bytes

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` com parâmetro inválido

---

```c
size_t disponivel;
uart_get_buffered_data_len(UART_NUM_2, &disponivel);

if (disponivel >= 10) {
    uint8_t pacote[10];
    uart_read_bytes(UART_NUM_2, pacote, 10, 0);   // já tem tudo, não espera
}
```
