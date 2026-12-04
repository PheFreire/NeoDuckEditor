**ledc_stop**

> `driver/ledc.h` — componente `esp_driver_ledc`

O `ledc_stop` para o sinal PWM de um canal e deixa o pino em um nível fixo escolhido, desligando a saída sem precisar mudar o duty

```c
#include "driver/ledc.h"

esp_err_t ledc_stop(ledc_mode_t speed_mode, ledc_channel_t channel, uint32_t idle_level);
```

- `speed_mode`: o modo do canal

- `channel`: o canal

- `idle_level`: o nível do pino depois de parar, `0` ou `1`

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` para parâmetros inválidos

> Para voltar a gerar o sinal, defina o duty com `ledc_set_duty` e aplique com `ledc_update_duty`

---

```c
ledc_stop(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, 0);   // motor parado, pino em 0
```

> Para um servo, parar o sinal deixa ele solto, sem força para manter a posição. Para segurar a posição, mantenha o PWM no duty do ângulo atual
