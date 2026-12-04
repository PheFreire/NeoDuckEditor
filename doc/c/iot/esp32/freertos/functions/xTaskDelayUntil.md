**xTaskDelayUntil**

> `freertos/task.h` — componente `freertos`

O `xTaskDelayUntil` bloqueia a task até um instante absoluto, calculado a partir do último despertar mais um período, fazendo a task acordar em intervalos fixos mesmo que o trabalho de cada ciclo demore tempos diferentes

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"

BaseType_t xTaskDelayUntil(TickType_t *const pxPreviousWakeTime,
                           const TickType_t xTimeIncrement);
```

- `pxPreviousWakeTime`: ponteiro para a variável com o tick do último despertar. Começa com `xTaskGetTickCount()` e é atualizada sozinha a cada chamada

- `xTimeIncrement`: o período, em ticks

---

> Devolve `pdTRUE` se a task esperou, ou `pdFALSE` se o instante já tinha passado, ou seja, o trabalho demorou mais que o período

> O `vTaskDelayUntil` é a forma antiga, sem valor devolvido, e continua existindo

---

```c
static void tarefa_amostragem(void *arg)
{
    const TickType_t periodo = pdMS_TO_TICKS(100);   // 10 amostras por segundo
    TickType_t ultimo = xTaskGetTickCount();

    while (1) {
        amostrar();   // pode demorar de 5 a 40 ms, o período continua 100 ms

        if (xTaskDelayUntil(&ultimo, periodo) == pdFALSE) {
            ESP_LOGW(TAG, "amostragem atrasou");
        }
    }
}
```

> Inicie o `ultimo` imediatamente antes do loop. Iniciar muito antes faz as primeiras chamadas acharem que estão atrasadas e não esperarem
