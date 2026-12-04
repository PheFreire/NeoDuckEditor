**gpio_get_level**

> `driver/gpio.h` — componente `esp_driver_gpio`

O `gpio_get_level` lê o nível atual de um pino de entrada, devolvendo `1` se ele está em nível alto e `0` se está em nível baixo

```c
#include "driver/gpio.h"

int gpio_get_level(gpio_num_t gpio_num);
```

- `gpio_num`: o pino

---

> Devolve `1` para nível alto e `0` para nível baixo

> Um pino que não existe devolve `0`, sem indicar erro

> Em um pino configurado só como saída, devolve sempre `0`. Para ler uma saída, configure com `GPIO_MODE_INPUT_OUTPUT`

---

```c
gpio_config_t cfg = {
    .pin_bit_mask = 1ULL << GPIO_NUM_27,
    .mode = GPIO_MODE_INPUT,
    .pull_down_en = GPIO_PULLDOWN_ENABLE,
};
gpio_config(&cfg);

if (gpio_get_level(GPIO_NUM_27)) {
    ESP_LOGI(TAG, "sensor de presença ativo");
}
```

> Um pino de entrada sem pull e sem nada ligado devolve valores aleatórios. Se a leitura muda sozinha, falta o resistor de pull (ver `../digital-input.md`)
