**uart_read_bytes**

> `driver/uart.h` — componente `esp_driver_uart`

O `uart_read_bytes` lê bytes recebidos pela UART do buffer do driver, esperando até chegar a quantidade pedida ou até o tempo limite acabar, e devolve quantos bytes conseguiu ler

```c
#include "driver/uart.h"

int uart_read_bytes(uart_port_t uart_num, void *buf, uint32_t length, TickType_t ticks_to_wait);
```

- `uart_num`: a porta

- `buf`: onde copiar os bytes

- `length`: o máximo de bytes a ler

- `ticks_to_wait`: quanto esperar por bytes

---

> Devolve quantos bytes foram lidos, de `0` a `length`, ou `-1` com parâmetro inválido

> Espera até ter `length` bytes **ou** o tempo acabar. Com um tempo limite, pode devolver menos que o pedido

> Não coloca `\0` no final. Os bytes lidos não são uma string até você terminar com `\0`

---

```c
uint8_t buf[128];
int n = uart_read_bytes(UART_NUM_2, buf, sizeof(buf) - 1, pdMS_TO_TICKS(50));
if (n > 0) {
    buf[n] = '\0';
    ESP_LOGI(TAG, "recebido: %s", (char *)buf);
}
```

---

**Lendo linha por linha**

Muitos dispositivos mandam mensagens terminadas em `\n`. Os bytes de uma linha podem chegar em várias leituras, então eles são juntados até o `\n` aparecer:

```c
static char linha[128];
static size_t usado = 0;

static void processar_bytes(void)
{
    uint8_t c;
    while (uart_read_bytes(UART_NUM_2, &c, 1, pdMS_TO_TICKS(20)) == 1) {
        if (c == '\n') {
            linha[usado] = '\0';
            ESP_LOGI(TAG, "linha: %s", linha);
            usado = 0;
        } else if (c != '\r' && usado < sizeof(linha) - 1) {
            linha[usado++] = c;
        }
    }
}
```

> O `uart_read_bytes` é chamado de uma task. Com `portMAX_DELAY` e `length` grande, a task fica esperando até completar o buffer, mesmo que uma mensagem curta já tenha chegado
