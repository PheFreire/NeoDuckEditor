**gpio_set_direction**

> `driver/gpio.h` — componente `esp_driver_gpio`

O `gpio_set_direction` define se um pino é entrada, saída, os dois ou desligado, mudando só a direção e mantendo as outras configurações do pino

```c
#include "driver/gpio.h"

esp_err_t gpio_set_direction(gpio_num_t gpio_num, gpio_mode_t mode);
```

- `gpio_num`: o pino

- `mode`: a direção

| `mode` | Direção |
|--------|---------|
| `GPIO_MODE_DISABLE` | desligado |
| `GPIO_MODE_INPUT` | entrada |
| `GPIO_MODE_OUTPUT` | saída |
| `GPIO_MODE_INPUT_OUTPUT` | saída que também pode ser lida |
| `GPIO_MODE_OUTPUT_OD` | saída open drain |
| `GPIO_MODE_INPUT_OUTPUT_OD` | saída open drain que também pode ser lida |

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` se o pino não existir ou não suportar o modo

---

```c
// pino de dados que alterna entre enviar e receber
gpio_set_direction(GPIO_NUM_4, GPIO_MODE_OUTPUT);
gpio_set_level(GPIO_NUM_4, 0);                     // envia um pulso
esp_rom_delay_us(500);

gpio_set_direction(GPIO_NUM_4, GPIO_MODE_INPUT);   // passa a ouvir a resposta
int resposta = gpio_get_level(GPIO_NUM_4);
```

> Para configurar direção, pull e interrupção de uma vez, o `gpio_config` é mais direto (ver `gpio_config.md`)
