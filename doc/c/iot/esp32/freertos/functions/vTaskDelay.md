**vTaskDelay**

> `freertos/task.h` — componente `freertos`

O `vTaskDelay` bloqueia a task que chamou por uma quantidade de ticks, liberando o núcleo para outras tasks durante a espera, e é a forma de pausar uma task sem gastar CPU

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"

void vTaskDelay(const TickType_t xTicksToDelay);
```

- `xTicksToDelay`: quantos ticks esperar, normalmente escrito com `pdMS_TO_TICKS(ms)`

---

> Não devolve nada

> A espera conta a partir da chamada. O tempo do trabalho antes dela não é descontado (ver `xTaskDelayUntil.md`)

> A precisão é de um tick. Com o tick padrão de 10 ms, `vTaskDelay(pdMS_TO_TICKS(15))` espera 10 ms

> Com `0`, não espera, mas deixa outras tasks prontas de mesma prioridade rodarem

---

```c
while (1) {
    gpio_set_level(GPIO_NUM_2, 1);
    vTaskDelay(pdMS_TO_TICKS(200));
    gpio_set_level(GPIO_NUM_2, 0);
    vTaskDelay(pdMS_TO_TICKS(800));
}
```

> Não use `vTaskDelay` dentro de ISR nem de callback do `esp_timer`. O primeiro aborta o chip e o segundo atrasa todos os outros timers
