**uart_param_config**

> `driver/uart.h` — componente `esp_driver_uart`

O `uart_param_config` configura os parâmetros da comunicação de uma porta UART, como a velocidade, a quantidade de bits de dado, a paridade, os bits de parada e o controle de fluxo

```c
#include "driver/uart.h"

esp_err_t uart_param_config(uart_port_t uart_num, const uart_config_t *uart_config);
```

- `uart_num`: a porta

- `uart_config`: ponteiro para a configuração

```c
typedef struct {
    int baud_rate;                       // 9600, 115200...
    uart_word_length_t data_bits;        // UART_DATA_8_BITS
    uart_parity_t parity;                // UART_PARITY_DISABLE, _EVEN, _ODD
    uart_stop_bits_t stop_bits;          // UART_STOP_BITS_1
    uart_hw_flowcontrol_t flow_ctrl;     // UART_HW_FLOWCTRL_DISABLE
    uint8_t rx_flow_ctrl_thresh;         // só com controle de fluxo
    uart_sclk_t source_clk;              // UART_SCLK_DEFAULT
} uart_config_t;
```

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` para parâmetros inválidos

---

```c
uart_config_t cfg = {
    .baud_rate = 115200,
    .data_bits = UART_DATA_8_BITS,
    .parity = UART_PARITY_DISABLE,
    .stop_bits = UART_STOP_BITS_1,
    .flow_ctrl = UART_HW_FLOWCTRL_DISABLE,
    .source_clk = UART_SCLK_DEFAULT,
};
ESP_ERROR_CHECK(uart_param_config(UART_NUM_2, &cfg));
```

> Preencha todos os campos. O valor `0` em `data_bits` e `stop_bits` não é o padrão `8N1`, e o `uart_param_config` recusa ou configura algo diferente do esperado
