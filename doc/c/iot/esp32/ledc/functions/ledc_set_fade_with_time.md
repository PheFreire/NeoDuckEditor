**ledc_set_fade_with_time**

> `driver/ledc.h` — componente `esp_driver_ledc`

O `ledc_set_fade_with_time` define um fade do duty atual de um canal até um duty alvo em um tempo máximo, deixando o hardware calcular os passos, mas sem começar o fade

```c
#include "driver/ledc.h"

esp_err_t ledc_set_fade_with_time(ledc_mode_t speed_mode, ledc_channel_t channel,
                                  uint32_t target_duty, int max_fade_time_ms);
```

- `speed_mode`: o modo do canal

- `channel`: o canal

- `target_duty`: o duty no fim do fade

- `max_fade_time_ms`: o tempo do fade em milissegundos

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, ou `ESP_ERR_INVALID_STATE` se o `ledc_fade_func_install` não foi chamado

> Só prepara. O fade começa no `ledc_fade_start` (ver `ledc_fade_start.md`)

> O fade sempre parte do duty atual do canal

---

```c
ledc_set_fade_with_time(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, 0, 3000);   // apaga em 3 s
ledc_fade_start(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, LEDC_FADE_NO_WAIT);
```

> O tempo é um máximo. Com poucos passos de duty entre o atual e o alvo, o fade pode terminar antes
