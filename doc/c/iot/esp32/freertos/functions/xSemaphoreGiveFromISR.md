**xSemaphoreGiveFromISR**

> `freertos/semphr.h` — componente `freertos`

O `xSemaphoreGiveFromISR` é a versão do `xSemaphoreGive` para usar dentro de uma interrupção, enchendo um semáforo binário ou contador sem esperar e avisando se isso acordou uma task de prioridade maior

```c
#include "freertos/FreeRTOS.h"
#include "freertos/semphr.h"

BaseType_t xSemaphoreGiveFromISR(SemaphoreHandle_t xSemaphore,
                                 BaseType_t *pxHigherPriorityTaskWoken);
```

- `xSemaphore`: o handle do semáforo binário ou contador

- `pxHigherPriorityTaskWoken`: ponteiro para uma variável iniciada com `pdFALSE`, vira `pdTRUE` se uma task mais prioritária acordou

---

> Devolve `pdTRUE`, ou `errQUEUE_FULL` se o semáforo já estava cheio

> Não pode ser usado com mutex

---

```c
static void IRAM_ATTR isr_fim_de_curso(void *arg)
{
    BaseType_t acordou = pdFALSE;
    xSemaphoreGiveFromISR(sinal_fim, &acordou);
    if (acordou) {
        portYIELD_FROM_ISR();
    }
}
```

> As regras gerais de ISR e do `portYIELD_FROM_ISR` estão em `../from-isr.md`
