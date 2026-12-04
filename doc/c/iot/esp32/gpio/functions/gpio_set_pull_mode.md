**gpio_set_pull_mode**

> `driver/gpio.h` — componente `esp_driver_gpio`

O `gpio_set_pull_mode` liga ou desliga os resistores internos de pull-up e pull-down de um pino, fixando o nível de uma entrada quando nada externo está forçando ela

```c
#include "driver/gpio.h"

esp_err_t gpio_set_pull_mode(gpio_num_t gpio_num, gpio_pull_mode_t pull);
```

- `gpio_num`: o pino

- `pull`: o modo

| `pull` | Resistor ligado |
|--------|-----------------|
| `GPIO_PULLUP_ONLY` | só o pull-up, solto lê `1` |
| `GPIO_PULLDOWN_ONLY` | só o pull-down, solto lê `0` |
| `GPIO_PULLUP_PULLDOWN` | os dois, solto fica no meio |
| `GPIO_FLOATING` | nenhum |

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` se o pino não existir ou não tiver pull, como os pinos `34` a `39`

---

```c
gpio_reset_pin(GPIO_NUM_4);
gpio_set_direction(GPIO_NUM_4, GPIO_MODE_INPUT);
gpio_set_pull_mode(GPIO_NUM_4, GPIO_PULLUP_ONLY);
```

> O pull interno é fraco, cerca de 45 kohms. Com fios longos ou ambientes com ruído, como perto de motores, um resistor externo de 4.7 a 10 kohms deixa a leitura mais estável
