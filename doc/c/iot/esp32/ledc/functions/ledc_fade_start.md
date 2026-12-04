**ledc_fade_start**

> `driver/ledc.h` — componente `esp_driver_ledc`

O `ledc_fade_start` começa o fade definido pelo `ledc_set_fade_with_time`, podendo esperar o fade terminar ou voltar na hora deixando o hardware continuar sozinho

```c
#include "driver/ledc.h"

esp_err_t ledc_fade_start(ledc_mode_t speed_mode, ledc_channel_t channel,
                          ledc_fade_mode_t fade_mode);
```

- `speed_mode`: o modo do canal

- `channel`: o canal

- `fade_mode`: `LEDC_FADE_WAIT_DONE` para bloquear até o fim, ou `LEDC_FADE_NO_WAIT` para voltar na hora

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, ou `ESP_ERR_INVALID_STATE` se o serviço de fade não estiver instalado

> Com `LEDC_FADE_WAIT_DONE` a task fica bloqueada sem gastar CPU

---

```c
// respiração: acende e apaga devagar, para sempre
while (1) {
    ledc_set_fade_with_time(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, 8191, 1500);
    ledc_fade_start(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, LEDC_FADE_WAIT_DONE);

    ledc_set_fade_with_time(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, 0, 1500);
    ledc_fade_start(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, LEDC_FADE_WAIT_DONE);
}
```

> Vários canais podem fazer fade ao mesmo tempo. Comece todos com `LEDC_FADE_NO_WAIT` e, se precisar esperar, espere o último
