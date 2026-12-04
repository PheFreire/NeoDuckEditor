**xEventGroupSetBits**

> `freertos/event_groups.h` — componente `freertos`

O `xEventGroupSetBits` liga um ou mais bits de um event group, acordando todas as tasks que estavam esperando por uma combinação que agora foi satisfeita

```c
#include "freertos/FreeRTOS.h"
#include "freertos/event_groups.h"

EventBits_t xEventGroupSetBits(EventGroupHandle_t xEventGroup,
                               const EventBits_t uxBitsToSet);
```

- `xEventGroup`: o handle do grupo

- `uxBitsToSet`: os bits a ligar, combinados com `|`

---

> Devolve o valor dos bits no momento em que a função voltou. Uma task que acordou e apagou os bits pode fazer esse valor não mostrar os bits que acabaram de ser ligados

> Ligar um bit que já estava ligado não muda nada

> Em ISR, use o `xEventGroupSetBitsFromISR`, que precisa da task de timers do FreeRTOS ligada

---

```c
static void ao_evento_wifi(void *arg, esp_event_base_t base, int32_t id, void *dados)
{
    if (base == IP_EVENT && id == IP_EVENT_STA_GOT_IP) {
        xEventGroupSetBits(eventos_wifi, WIFI_CONECTADO);
    }
}
```
