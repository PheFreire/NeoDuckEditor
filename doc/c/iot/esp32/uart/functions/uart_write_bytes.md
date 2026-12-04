**uart_write_bytes**

> `driver/uart.h` — componente `esp_driver_uart`

O `uart_write_bytes` envia bytes pela UART, copiando os dados para o buffer de envio do driver ou esperando que eles entrem no FIFO do hardware quando não há buffer, e volta antes da transmissão terminar no fio

```c
#include "driver/uart.h"

int uart_write_bytes(uart_port_t uart_num, const void *src, size_t size);
```

- `uart_num`: a porta

- `src`: ponteiro para os bytes a enviar

- `size`: quantos bytes enviar

---

> Devolve quantos bytes foram colocados para envio, ou `-1` com parâmetro inválido

> Espera enquanto não houver espaço no buffer ou no FIFO, então pode bloquear a task

> Os bytes ainda podem estar saindo pelo pino quando a função volta. Para esperar o fim da transmissão, use `uart_wait_tx_done(porta, tempo)`

---

```c
const char *cmd = "AT+VERSION\r\n";
uart_write_bytes(UART_NUM_2, cmd, strlen(cmd));
```

```c
// formatando antes de enviar
char linha[64];
int n = snprintf(linha, sizeof(linha), "TEMP=%.1f\n", temp);
uart_write_bytes(UART_NUM_2, linha, n);
```

> O `size` é a quantidade de bytes. Para uma string, use o `strlen`, e não o `sizeof` de um ponteiro, que dá 4 no ESP32 (ver `doc/c/string/strlen.md`)
