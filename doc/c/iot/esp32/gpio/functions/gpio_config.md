**gpio_config**

> `driver/gpio.h` — componente `esp_driver_gpio`

O `gpio_config` configura um ou mais pinos de uma vez a partir de uma struct, definindo direção, resistores de pull e tipo de interrupção para todos os pinos marcados na máscara

```c
#include "driver/gpio.h"

esp_err_t gpio_config(const gpio_config_t *pGPIOConfig);
```

- `pGPIOConfig`: ponteiro para a struct com a configuração

```c
typedef struct {
    uint64_t pin_bit_mask;           // um bit para cada pino, 1ULL << número
    gpio_mode_t mode;                // GPIO_MODE_INPUT, GPIO_MODE_OUTPUT...
    gpio_pullup_t pull_up_en;        // GPIO_PULLUP_ENABLE ou GPIO_PULLUP_DISABLE
    gpio_pulldown_t pull_down_en;    // GPIO_PULLDOWN_ENABLE ou GPIO_PULLDOWN_DISABLE
    gpio_int_type_t intr_type;       // GPIO_INTR_DISABLE, GPIO_INTR_NEGEDGE...
} gpio_config_t;
```

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` se a máscara tiver um pino que não existe ou um modo que o pino não suporta, como saída nos pinos `34` a `39`

> Campos não preenchidos no inicializador ficam `0`, que significa modo desligado, sem pull e sem interrupção

> Configurar a interrupção aqui não instala a ISR. Isso é feito com `gpio_install_isr_service` e `gpio_isr_handler_add` (ver `../interrupts.md`)

---

```c
gpio_config_t saidas = {
    .pin_bit_mask = (1ULL << GPIO_NUM_4) | (1ULL << GPIO_NUM_5) | (1ULL << GPIO_NUM_18),
    .mode = GPIO_MODE_OUTPUT,
};
ESP_ERROR_CHECK(gpio_config(&saidas));
```

---

**A máscara de pinos**

Cada bit do `pin_bit_mask` representa um pino. O bit `4` ligado quer dizer GPIO 4:

```c
1ULL << GPIO_NUM_4                              // 0b10000, só o GPIO 4
(1ULL << GPIO_NUM_4) | (1ULL << GPIO_NUM_5)     // GPIO 4 e GPIO 5
```

> O `1ULL` é obrigatório. Com `1 << 33`, o `1` é um `int` de 32 bits e o deslocamento passa do tamanho dele, o que é comportamento indefinido e configura o pino errado para os GPIO acima de `31`
