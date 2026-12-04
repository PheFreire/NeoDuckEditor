**ledc_channel_config**

> `driver/ledc.h` — componente `esp_driver_ledc`

O `ledc_channel_config` configura um canal do LEDC, ligando ele a um pino e a um timer já configurado e definindo o duty inicial, e a partir dele o pino começa a gerar o sinal PWM

```c
#include "driver/ledc.h"

esp_err_t ledc_channel_config(const ledc_channel_config_t *ledc_conf);
```

- `ledc_conf`: ponteiro para a struct com a configuração

```c
typedef struct {
    int gpio_num;                  // pino de saída
    ledc_mode_t speed_mode;        // o mesmo modo do timer
    ledc_channel_t channel;        // LEDC_CHANNEL_0 a LEDC_CHANNEL_7
    ledc_intr_type_t intr_type;    // LEDC_INTR_DISABLE
    ledc_timer_t timer_sel;        // qual timer usar
    uint32_t duty;                 // duty inicial
    int hpoint;                    // atraso do início do pulso, normalmente 0
    // ... flags
} ledc_channel_config_t;
```

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` para parâmetros inválidos

> Configura o pino como saída sozinho. Não precisa de `gpio_config` antes

> O sinal começa na hora com o `duty` inicial

---

```c
// LED RGB, três canais no mesmo timer
const int pinos[3] = { GPIO_NUM_25, GPIO_NUM_26, GPIO_NUM_27 };

for (int i = 0; i < 3; i++) {
    ledc_channel_config_t canal = {
        .gpio_num = pinos[i],
        .speed_mode = LEDC_LOW_SPEED_MODE,
        .channel = LEDC_CHANNEL_0 + i,
        .timer_sel = LEDC_TIMER_0,
        .duty = 0,
    };
    ESP_ERROR_CHECK(ledc_channel_config(&canal));
}
```

> Para um LED ou carga ativa em nível baixo, como um LED ligado entre o `3.3 V` e o pino, o campo `.flags.output_invert = 1` inverte o sinal, e o duty continua significando brilho
