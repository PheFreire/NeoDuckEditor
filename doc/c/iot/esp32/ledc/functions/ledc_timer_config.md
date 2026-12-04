**ledc_timer_config**

> `driver/ledc.h` — componente `esp_driver_ledc`

O `ledc_timer_config` configura um dos timers do LEDC com a frequência e a resolução do PWM, que vão valer para todos os canais ligados a esse timer

```c
#include "driver/ledc.h"

esp_err_t ledc_timer_config(const ledc_timer_config_t *timer_conf);
```

- `timer_conf`: ponteiro para a struct com a configuração

```c
typedef struct {
    ledc_mode_t speed_mode;              // LEDC_LOW_SPEED_MODE
    ledc_timer_bit_t duty_resolution;    // LEDC_TIMER_1_BIT a LEDC_TIMER_20_BIT
    ledc_timer_t timer_num;              // LEDC_TIMER_0 a LEDC_TIMER_3
    uint32_t freq_hz;                    // frequência do PWM
    ledc_clk_cfg_t clk_cfg;              // LEDC_AUTO_CLK escolhe o clock sozinho
} ledc_timer_config_t;
```

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG` para parâmetros inválidos, ou `ESP_FAIL` se a combinação de frequência e resolução for impossível

> Precisa ser chamado antes do `ledc_channel_config` dos canais que usam o timer

---

```c
ledc_timer_config_t timer = {
    .speed_mode = LEDC_LOW_SPEED_MODE,
    .duty_resolution = LEDC_TIMER_10_BIT,
    .timer_num = LEDC_TIMER_0,
    .freq_hz = 20000,                  // 20 kHz, acima do que o ouvido escuta
    .clk_cfg = LEDC_AUTO_CLK,
};
ESP_ERROR_CHECK(ledc_timer_config(&timer));
```

> Motores com PWM abaixo de 20 kHz fazem um chiado audível. Subir a frequência elimina o ruído, mas exige baixar a resolução (ver `../pwm.md`)
