**xEventGroupWaitBits**

> `freertos/event_groups.h` — componente `freertos`

O `xEventGroupWaitBits` bloqueia a task até que um ou todos os bits escolhidos de um event group estejam ligados, ou até o tempo de espera acabar, podendo apagar esses bits automaticamente ao sair

```c
#include "freertos/FreeRTOS.h"
#include "freertos/event_groups.h"

EventBits_t xEventGroupWaitBits(EventGroupHandle_t xEventGroup,
                                const EventBits_t uxBitsToWaitFor,
                                const BaseType_t xClearOnExit,
                                const BaseType_t xWaitForAllBits,
                                TickType_t xTicksToWait);
```

- `xEventGroup`: o handle do grupo

- `uxBitsToWaitFor`: os bits esperados, combinados com `|`

- `xClearOnExit`: `pdTRUE` desliga os bits esperados ao sair, se a condição foi satisfeita. `pdFALSE` deixa como estão

- `xWaitForAllBits`: `pdTRUE` espera **todos** os bits. `pdFALSE` acorda com **qualquer** um deles

- `xTicksToWait`: quanto esperar

---

> Devolve o valor dos bits no momento em que acordou, antes de apagar. Teste os bits no valor devolvido para saber se a condição foi satisfeita ou se o tempo acabou

---

```c
EventBits_t bits = xEventGroupWaitBits(eventos_wifi,
                                       WIFI_CONECTADO | WIFI_FALHOU,
                                       pdFALSE,          // não apaga
                                       pdFALSE,          // qualquer um dos dois
                                       pdMS_TO_TICKS(15000));

if (bits & WIFI_CONECTADO) {
    ESP_LOGI(TAG, "conectado");
} else if (bits & WIFI_FALHOU) {
    ESP_LOGE(TAG, "senha errada ou rede não encontrada");
} else {
    ESP_LOGE(TAG, "tempo esgotado");
}
```

| `xClearOnExit` | `xWaitForAllBits` | Uso |
|----------------|-------------------|-----|
| `pdFALSE` | `pdTRUE` | esperar várias condições permanentes, como Wi-Fi e sensor prontos |
| `pdFALSE` | `pdFALSE` | esperar o primeiro de vários resultados, como conectou ou falhou |
| `pdTRUE` | `pdFALSE` | consumir eventos, cada evento acorda uma vez |
