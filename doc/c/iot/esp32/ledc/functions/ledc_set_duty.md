**ledc_set_duty**

> `driver/ledc.h` — componente `esp_driver_ledc`

O `ledc_set_duty` define o novo duty de um canal, guardando o valor para ser aplicado no próximo `ledc_update_duty`, sem mudar o sinal na hora

```c
#include "driver/ledc.h"

esp_err_t ledc_set_duty(ledc_mode_t speed_mode, ledc_channel_t channel, uint32_t duty);
```

- `speed_mode`: o modo do canal

- `channel`: o canal

- `duty`: o novo duty, de `0` a `2^resolução - 1`

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` para parâmetros inválidos

> Só tem efeito depois do `ledc_update_duty` (ver `ledc_update_duty.md`)

---

```c
for (uint32_t d = 0; d <= 8191; d += 64) {
    ledc_set_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, d);
    ledc_update_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0);
    vTaskDelay(pdMS_TO_TICKS(10));
}
```

> O brilho percebido pelo olho não é proporcional ao duty. De 0% a 10% a mudança parece enorme, e de 80% a 100% quase não se nota. Para um ajuste que pareça uniforme, eleve a fração ao quadrado: `duty = DUTY_MAX * f * f`, com `f` de `0.0` a `1.0`
