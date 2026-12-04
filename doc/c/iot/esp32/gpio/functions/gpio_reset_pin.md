**gpio_reset_pin**

> `driver/gpio.h` — componente `esp_driver_gpio`

O `gpio_reset_pin` volta um pino ao estado padrão, selecionando a função de GPIO, desligando a entrada e a saída e ligando o pull-up, o que é útil antes de configurar um pino com as funções separadas ou para desfazer o uso por outro periférico

```c
#include "driver/gpio.h"

esp_err_t gpio_reset_pin(gpio_num_t gpio_num);
```

- `gpio_num`: o pino

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` se o pino não existir

> Depois dele o pino não é entrada nem saída. É preciso chamar `gpio_set_direction` antes de usar

---

```c
gpio_reset_pin(GPIO_NUM_2);
gpio_set_direction(GPIO_NUM_2, GPIO_MODE_OUTPUT);
gpio_set_level(GPIO_NUM_2, 1);
```

> Alguns pinos saem do boot ligados a outras funções, como JTAG nos pinos `12` a `15`. O `gpio_reset_pin` e o `gpio_config` devolvem o pino para a função de GPIO
