**uart**

> `driver/uart.h` — componente `esp_driver_uart`

A UART (Universal Asynchronous Receiver Transmitter) é o periférico de comunicação serial do ESP32, que envia e recebe bytes um bit de cada vez por dois fios, TX e RX, sem um sinal de clock compartilhado, e é usada para conversar com módulos GPS, GSM, leitores RFID, outros microcontroladores e o computador

```c
#include "driver/uart.h"

#define UART_PORTA UART_NUM_2
#define PINO_TX    GPIO_NUM_17
#define PINO_RX    GPIO_NUM_16

void app_main(void)
{
    uart_config_t cfg = {
        .baud_rate = 9600,
        .data_bits = UART_DATA_8_BITS,
        .parity = UART_PARITY_DISABLE,
        .stop_bits = UART_STOP_BITS_1,
        .flow_ctrl = UART_HW_FLOWCTRL_DISABLE,
        .source_clk = UART_SCLK_DEFAULT,
    };
    ESP_ERROR_CHECK(uart_driver_install(UART_PORTA, 1024, 0, 0, NULL, 0));
    ESP_ERROR_CHECK(uart_param_config(UART_PORTA, &cfg));
    ESP_ERROR_CHECK(uart_set_pin(UART_PORTA, PINO_TX, PINO_RX, UART_PIN_NO_CHANGE, UART_PIN_NO_CHANGE));

    uint8_t buffer[128];
    while (1) {
        int lidos = uart_read_bytes(UART_PORTA, buffer, sizeof(buffer), pdMS_TO_TICKS(100));
        if (lidos > 0) {
            uart_write_bytes(UART_PORTA, buffer, lidos);   // devolve o que chegou (eco)
        }
    }
}
```

---

**Ligação**

```text
ESP32                 outro dispositivo
TX (GPIO 17) ───────► RX
RX (GPIO 16) ◄─────── TX
GND ───────────────── GND
```

- O TX de um vai no RX do outro, cruzado

- O `GND` precisa ser comum, senão os níveis não têm referência

- O ESP32 trabalha com `3.3 V`. Um dispositivo de `5 V` precisa de conversor de nível no TX dele, que entra no RX do ESP32

---

**Portas**

| Porta | Pinos padrão | Uso |
|-------|--------------|-----|
| `UART_NUM_0` | TX `1`, RX `3` | console, `printf`, `ESP_LOGx`, gravação |
| `UART_NUM_1` | TX `10`, RX `9` | os padrão são pinos da flash, sempre use `uart_set_pin` |
| `UART_NUM_2` | TX `17`, RX `16` | livre, a escolha mais comum |

- Qualquer GPIO de saída pode ser TX e qualquer GPIO pode ser RX, escolhidos no `uart_set_pin`

---

**Parâmetros da comunicação**

Os dois lados precisam usar exatamente os mesmos parâmetros:

| Parâmetro | Valor comum | Significa |
|-----------|-------------|-----------|
| baud rate | `9600`, `115200` | bits por segundo |
| data bits | 8 | bits de dado por byte |
| paridade | nenhuma | bit extra de verificação |
| stop bits | 1 | bits de fim de cada byte |

- Esse conjunto é chamado de `8N1`, e é o padrão de quase todo dispositivo

- Baud rate diferente nos dois lados aparece como bytes aleatórios chegando

---

**O driver e os buffers**

```text
uart_write_bytes  →  buffer TX (heap)  →  FIFO TX (128 bytes, hardware)  →  pino TX
pino RX  →  FIFO RX (128 bytes, hardware)  →  buffer RX (heap)  →  uart_read_bytes
```

- O hardware tem só 128 bytes de FIFO. O driver copia para um buffer maior na heap, em interrupção, para nenhum byte ser perdido enquanto a task está ocupada

| Função | O que faz | Ver |
|--------|-----------|-----|
| `uart_driver_install` | instala o driver e aloca os buffers | `functions/uart_driver_install.md` |
| `uart_param_config` | baud rate, bits, paridade | `functions/uart_param_config.md` |
| `uart_set_pin` | escolhe os pinos | `functions/uart_set_pin.md` |
| `uart_write_bytes` | envia bytes | `functions/uart_write_bytes.md` |
| `uart_read_bytes` | recebe bytes | `functions/uart_read_bytes.md` |
| `uart_get_buffered_data_len` | quantos bytes estão esperando | `functions/uart_get_buffered_data_len.md` |
| `uart_flush_input` | descarta os bytes recebidos | `functions/uart_flush_input.md` |
| `uart_driver_delete` | remove o driver | `functions/uart_driver_delete.md` |

> Não instale o driver na `UART_NUM_0` para outro uso sem desligar o console no `menuconfig`. Ela é a saída do `printf` e do monitor, e os dois usos se misturam
