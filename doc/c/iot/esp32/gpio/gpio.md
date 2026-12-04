**gpio**

> `driver/gpio.h` — componente `esp_driver_gpio`

O GPIO (General Purpose Input Output) é o periférico que controla os pinos digitais do ESP32, permitindo colocar um pino em `3.3 V` ou `0 V` para acionar LEDs, relés e transistores, ler se um pino está em nível alto ou baixo para saber o estado de botões e sensores digitais, e gerar interrupções quando o nível de um pino muda

```c
#include "driver/gpio.h"

void app_main(void)
{
    gpio_config_t led = {
        .pin_bit_mask = 1ULL << GPIO_NUM_2,
        .mode = GPIO_MODE_OUTPUT,
    };
    gpio_config(&led);

    gpio_config_t botao = {
        .pin_bit_mask = 1ULL << GPIO_NUM_0,
        .mode = GPIO_MODE_INPUT,
        .pull_up_en = GPIO_PULLUP_ENABLE,
    };
    gpio_config(&botao);

    while (1) {
        int apertado = gpio_get_level(GPIO_NUM_0) == 0;   // pull-up: apertado lê 0
        gpio_set_level(GPIO_NUM_2, apertado);             // LED acompanha o botão
        vTaskDelay(pdMS_TO_TICKS(10));
    }
}
```

---

**Conteúdo**

| Assunto | O que cobre | Ver |
|---------|-------------|-----|
| saída digital | LED, relé, transistor, open drain | `digital-output.md` |
| entrada digital | botão, pull-up, pull-down, bounce | `digital-input.md` |
| interrupções | ISR por borda ou nível, fila para task | `interrupts.md` |

- Cada função tem sua nota em `functions/`

- Quais pinos podem ser usados está em `../concepts/pinout.md`

---

**Níveis lógicos**

| Nível | Tensão | Valor no código |
|-------|--------|-----------------|
| alto | `3.3 V` | `1` |
| baixo | `0 V` | `0` |

- Uma entrada lê `1` acima de cerca de `2.5 V` e `0` abaixo de cerca de `0.8 V`. Entre os dois, o valor é imprevisível

- Uma saída aguenta até cerca de `20 mA` com segurança. Para cargas maiores, como motores e relés, use um transistor

---

**Duas formas de configurar**

```c
// 1. gpio_config: vários pinos e todas as opções de uma vez
gpio_config_t cfg = {
    .pin_bit_mask = (1ULL << GPIO_NUM_4) | (1ULL << GPIO_NUM_5),
    .mode = GPIO_MODE_OUTPUT,
};
gpio_config(&cfg);

// 2. funções separadas: um pino, uma opção por vez
gpio_reset_pin(GPIO_NUM_4);
gpio_set_direction(GPIO_NUM_4, GPIO_MODE_OUTPUT);
gpio_set_pull_mode(GPIO_NUM_4, GPIO_FLOATING);
```

| Função | O que faz | Ver |
|--------|-----------|-----|
| `gpio_config` | configura um ou mais pinos com uma struct | `functions/gpio_config.md` |
| `gpio_reset_pin` | volta o pino ao estado padrão | `functions/gpio_reset_pin.md` |
| `gpio_set_direction` | entrada, saída ou os dois | `functions/gpio_set_direction.md` |
| `gpio_set_level` | escreve `0` ou `1` em uma saída | `functions/gpio_set_level.md` |
| `gpio_get_level` | lê `0` ou `1` de uma entrada | `functions/gpio_get_level.md` |
| `gpio_set_pull_mode` | liga o pull-up ou o pull-down | `functions/gpio_set_pull_mode.md` |
| `gpio_set_intr_type` | escolhe quando a interrupção dispara | `functions/gpio_set_intr_type.md` |
| `gpio_install_isr_service` | prepara as interrupções por pino | `functions/gpio_install_isr_service.md` |
| `gpio_isr_handler_add` | liga uma função a um pino | `functions/gpio_isr_handler_add.md` |
| `gpio_isr_handler_remove` | desliga a função de um pino | `functions/gpio_isr_handler_remove.md` |

> O `gpio_num_t` é um `enum` com os nomes `GPIO_NUM_0` a `GPIO_NUM_39`. Um `int` com o número do pino também funciona, porque o `enum` é convertido de `int` sem cast (ver `doc/c/types/enum.md`)
