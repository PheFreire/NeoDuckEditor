**xEventGroupClearBits**

> `freertos/event_groups.h` — componente `freertos`

O `xEventGroupClearBits` desliga um ou mais bits de um event group, normalmente para marcar que uma condição deixou de ser verdadeira, como o Wi-Fi que caiu

```c
#include "freertos/FreeRTOS.h"
#include "freertos/event_groups.h"

EventBits_t xEventGroupClearBits(EventGroupHandle_t xEventGroup,
                                 const EventBits_t uxBitsToClear);
```

- `xEventGroup`: o handle do grupo

- `uxBitsToClear`: os bits a desligar, combinados com `|`

---

> Devolve o valor dos bits **antes** de desligar

> Não acorda nenhuma task. Esperas por bits desligados não existem no event group

---

```c
if (base == WIFI_EVENT && id == WIFI_EVENT_STA_DISCONNECTED) {
    xEventGroupClearBits(eventos_wifi, WIFI_CONECTADO);
    esp_wifi_connect();   // tenta de novo
}
```

> Uma task que precisa saber o estado atual sem esperar pode usar o `xEventGroupGetBits(grupo)` e testar o bit com `&`
