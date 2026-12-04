**esp_sleep_enable_timer_wakeup**

> `esp_sleep.h` — componente `esp_hw_support`

O `esp_sleep_enable_timer_wakeup` liga o timer do RTC como fonte para acordar o chip, definindo quanto tempo ele vai dormir no próximo light sleep ou deep sleep

```c
#include "esp_sleep.h"

esp_err_t esp_sleep_enable_timer_wakeup(uint64_t time_in_us);
```

- `time_in_us`: quanto tempo dormir, em microssegundos

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` se o tempo for grande demais para o timer do RTC

> Só configura. O chip só dorme depois do `esp_deep_sleep_start` ou do `esp_light_sleep_start`

> A configuração continua valendo para os próximos sleeps até ser desligada com `esp_sleep_disable_wakeup_source(ESP_SLEEP_WAKEUP_TIMER)`

---

```c
esp_sleep_enable_timer_wakeup(10 * 60 * 1000000ULL);   // 10 minutos
esp_deep_sleep_start();
```

> O `ULL` no final é necessário. `10 * 60 * 1000000` calculado como `int` passa do limite de 32 bits (cerca de 2,1 bilhões) e estoura antes de chegar no `uint64_t` (ver `doc/c/types/uintmax_t.md`)

---

**Combinando com outras fontes**

Várias fontes podem estar ligadas ao mesmo tempo, e o chip acorda pela primeira que acontecer:

```c
esp_sleep_enable_timer_wakeup(60 * 1000000ULL);     // acorda em 1 minuto
esp_sleep_enable_ext0_wakeup(GPIO_NUM_33, 0);       // ou quando o GPIO 33 for para 0
esp_deep_sleep_start();
```

- Depois de acordar, o `esp_sleep_get_wakeup_cause` diz qual foi (ver `esp_sleep_get_wakeup_cause.md`)
