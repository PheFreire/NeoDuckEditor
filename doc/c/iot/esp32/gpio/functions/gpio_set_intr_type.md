**gpio_set_intr_type**

> `driver/gpio.h` — componente `esp_driver_gpio`

O `gpio_set_intr_type` escolhe em qual mudança de nível um pino dispara interrupção, permitindo mudar o tipo depois da configuração inicial ou desligar a interrupção do pino sem remover a ISR

```c
#include "driver/gpio.h"

esp_err_t gpio_set_intr_type(gpio_num_t gpio_num, gpio_int_type_t intr_type);
```

- `gpio_num`: o pino

- `intr_type`: `GPIO_INTR_DISABLE`, `GPIO_INTR_POSEDGE`, `GPIO_INTR_NEGEDGE`, `GPIO_INTR_ANYEDGE`, `GPIO_INTR_LOW_LEVEL` ou `GPIO_INTR_HIGH_LEVEL` (ver `../interrupts.md`)

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` se o pino ou o tipo forem inválidos

---

```c
// alterna entre esperar o aperto e esperar a soltura
gpio_set_intr_type(GPIO_NUM_0, GPIO_INTR_NEGEDGE);   // espera apertar
// ... depois do aperto
gpio_set_intr_type(GPIO_NUM_0, GPIO_INTR_POSEDGE);   // espera soltar
```

> Para pausar a interrupção de um pino por um tempo, como durante o bounce, o `gpio_intr_disable(pino)` e o `gpio_intr_enable(pino)` desligam e religam sem mudar o tipo
