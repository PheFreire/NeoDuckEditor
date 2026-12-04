**ledc_set_freq**

> `driver/ledc.h` — componente `esp_driver_ledc`

O `ledc_set_freq` muda a frequência de um timer do LEDC que já está rodando, afetando todos os canais ligados a ele, mantendo a resolução configurada

```c
#include "driver/ledc.h"

esp_err_t ledc_set_freq(ledc_mode_t speed_mode, ledc_timer_t timer_num, uint32_t freq_hz);
```

- `speed_mode`: o modo do timer

- `timer_num`: o timer

- `freq_hz`: a nova frequência

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, ou `ESP_FAIL` se a frequência não for possível com a resolução atual

> O duty dos canais continua o mesmo número, então a porcentagem do duty não muda

---

```c
// buzzer tocando uma escala, duty fixo em 50%
const uint32_t notas[] = { 262, 294, 330, 349, 392, 440, 494, 523 };   // dó a dó

ledc_set_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, 512);   // 50% em 10 bits
ledc_update_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0);

for (int i = 0; i < 8; i++) {
    ledc_set_freq(LEDC_LOW_SPEED_MODE, LEDC_TIMER_0, notas[i]);
    vTaskDelay(pdMS_TO_TICKS(300));
}

ledc_stop(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, 0);   // silêncio
```
