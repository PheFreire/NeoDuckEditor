**pdMS_TO_TICKS**

> `freertos/FreeRTOS.h` — componente `freertos`

O `pdMS_TO_TICKS` é uma macro que converte um tempo em milissegundos para a quantidade de ticks correspondente, conforme a frequência do tick configurada, e é a forma certa de escrever qualquer tempo de espera do FreeRTOS

```c
#include "freertos/FreeRTOS.h"

TickType_t pdMS_TO_TICKS(ms);
```

- `ms`: o tempo em milissegundos

---

> Devolve a quantidade de ticks, arredondada para baixo

> Com o tick padrão de 100 Hz, valores abaixo de 10 ms viram `0`

---

```c
vTaskDelay(pdMS_TO_TICKS(500));          // 50 ticks
xQueueReceive(fila, &d, pdMS_TO_TICKS(100));
xSemaphoreTake(mutex, pdMS_TO_TICKS(20));
```

| Escrita | Com tick de 100 Hz | Com tick de 1000 Hz |
|---------|-------------------|---------------------|
| `vTaskDelay(100)` | 1000 ms | 100 ms |
| `vTaskDelay(pdMS_TO_TICKS(100))` | 100 ms | 100 ms |

- Escrever o número de ticks direto deixa o código dependente do `CONFIG_FREERTOS_HZ`. Com o `pdMS_TO_TICKS` o tempo é o mesmo em qualquer configuração

> O caminho contrário, de ticks para milissegundos, é `ticks * portTICK_PERIOD_MS`
