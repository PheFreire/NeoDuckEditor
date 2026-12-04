**xSemaphoreGive**

> `freertos/semphr.h` — componente `freertos`

O `xSemaphoreGive` devolve um mutex que a task pegou, ou enche um semáforo binário, acordando uma task que estiver esperando por ele no `xSemaphoreTake`

```c
#include "freertos/FreeRTOS.h"
#include "freertos/semphr.h"

BaseType_t xSemaphoreGive(SemaphoreHandle_t xSemaphore);
```

- `xSemaphore`: o handle do semáforo ou mutex

---

> Devolve `pdTRUE`, ou `pdFALSE` se o semáforo binário já estava cheio ou se a task tentou devolver um mutex que não pegou

> Não espera nunca

> Não pode ser usado em ISR (ver `xSemaphoreGiveFromISR.md`)

---

```c
xSemaphoreTake(mutex, portMAX_DELAY);

if (erro) {
    xSemaphoreGive(mutex);   // devolve também no caminho de erro
    return ESP_FAIL;
}

atualizar();
xSemaphoreGive(mutex);
return ESP_OK;
```

> Todo caminho de saída depois do `Take` precisa de um `Give`. Um `return` no meio esquecendo o `Give` deixa o mutex preso para sempre
