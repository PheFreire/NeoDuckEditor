**ledc_update_duty**

> `driver/ledc.h` — componente `esp_driver_ledc`

O `ledc_update_duty` aplica no canal o duty definido pelo último `ledc_set_duty`, e a mudança acontece no início do próximo período do PWM, para não gerar um pulso cortado no meio

```c
#include "driver/ledc.h"

esp_err_t ledc_update_duty(ledc_mode_t speed_mode, ledc_channel_t channel);
```

- `speed_mode`: o modo do canal

- `channel`: o canal

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` para parâmetros inválidos

---

```c
// muda os três canais de um LED RGB e aplica juntos
ledc_set_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, vermelho);
ledc_set_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_1, verde);
ledc_set_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_2, azul);

ledc_update_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0);
ledc_update_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_1);
ledc_update_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_2);
```

> Esquecer o `ledc_update_duty` é o erro mais comum com o LEDC. O `ledc_set_duty` sozinho não muda nada no pino
