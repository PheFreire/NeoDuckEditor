**xSemaphoreTake**

> `freertos/semphr.h` — componente `freertos`

O `xSemaphoreTake` pega um semáforo ou mutex, bloqueando a task enquanto ele estiver ocupado ou vazio até ser liberado ou o tempo de espera acabar

```c
#include "freertos/FreeRTOS.h"
#include "freertos/semphr.h"

BaseType_t xSemaphoreTake(SemaphoreHandle_t xSemaphore, TickType_t xTicksToWait);
```

- `xSemaphore`: o handle do semáforo ou mutex

- `xTicksToWait`: quanto esperar. `0` para tentar sem esperar, `portMAX_DELAY` para esperar para sempre

---

> Devolve `pdTRUE` se conseguiu pegar, ou `pdFALSE` se o tempo acabou

> Com `pdFALSE` a task **não** está com o semáforo. Entrar na seção crítica sem testar o retorno anula a proteção

---

```c
if (xSemaphoreTake(mutex_dados, pdMS_TO_TICKS(50)) == pdTRUE) {
    dados_compartilhados.valor = novo;
    xSemaphoreGive(mutex_dados);
} else {
    ESP_LOGW(TAG, "dados ocupados há mais de 50 ms");
}
```

> Com `portMAX_DELAY` e um mutex que nunca é devolvido, a task fica bloqueada para sempre sem nenhuma mensagem. Um tempo limite com log ajuda a encontrar esse tipo de deadlock (ver `doc/c/thread/pthread/summary.md`)
