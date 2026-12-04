**ulTaskNotifyTake**

> `freertos/task.h` — componente `freertos`

O `ulTaskNotifyTake` faz a task esperar até receber uma notificação, consumindo o contador de notificação ao acordar, e é o lado que recebe do `xTaskNotifyGive`

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"

uint32_t ulTaskNotifyTake(BaseType_t xClearCountOnExit, TickType_t xTicksToWait);
```

- `xClearCountOnExit`: `pdTRUE` zera o contador ao sair, tratando várias notificações como uma só. `pdFALSE` só decrementa um, tratando uma notificação por vez

- `xTicksToWait`: quanto esperar se o contador estiver em `0`

---

> Devolve o valor do contador antes de zerar ou decrementar. `0` quer dizer que o tempo acabou sem notificação

> Só pode ser chamado pela própria task. Não existe como esperar a notificação de outra

---

```c
while (1) {
    uint32_t avisos = ulTaskNotifyTake(pdTRUE, pdMS_TO_TICKS(1000));

    if (avisos == 0) {
        ESP_LOGW(TAG, "nada em 1 s");
        continue;
    }

    ESP_LOGI(TAG, "%lu avisos acumulados", avisos);
    processar();
}
```

| `xClearCountOnExit` | Três notificações antes de consumir |
|---------------------|-------------------------------------|
| `pdTRUE` | uma volta do loop, devolve `3` |
| `pdFALSE` | três voltas do loop, devolve `3`, `2` e `1` |
