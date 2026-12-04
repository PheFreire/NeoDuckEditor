**uart_driver_delete**

> `driver/uart.h` — componente `esp_driver_uart`

O `uart_driver_delete` remove o driver de uma porta UART, liberando os buffers, a fila de eventos e a interrupção alocados pelo `uart_driver_install`

```c
#include "driver/uart.h"

esp_err_t uart_driver_delete(uart_port_t uart_num);
```

- `uart_num`: a porta

---

> Devolve `ESP_OK`, ou `ESP_FAIL` com porta inválida

> Bytes ainda não enviados e não lidos são perdidos

---

```c
uart_wait_tx_done(UART_NUM_2, pdMS_TO_TICKS(100));   // termina de enviar
uart_driver_delete(UART_NUM_2);
```

> Nenhuma task pode estar usando a porta nesse momento, inclusive a task que lê a fila de eventos
