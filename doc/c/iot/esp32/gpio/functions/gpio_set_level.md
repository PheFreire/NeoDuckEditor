**gpio_set_level**

> `driver/gpio.h` — componente `esp_driver_gpio`

O `gpio_set_level` coloca um pino de saída em nível alto (`3.3 V`) ou baixo (`0 V`), sendo a função usada para ligar e desligar qualquer coisa conectada a um GPIO

```c
#include "driver/gpio.h"

esp_err_t gpio_set_level(gpio_num_t gpio_num, uint32_t level);
```

- `gpio_num`: o pino

- `level`: `0` para baixo, qualquer outro valor para alto

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` se o pino não existir

> Em um pino que não é saída, a função não dá erro mas o pino não muda. O nível é guardado e aparece quando o pino virar saída

> O nível muda na hora, em poucos ciclos de clock

---

```c
gpio_set_level(GPIO_NUM_2, 1);   // liga
gpio_set_level(GPIO_NUM_2, 0);   // desliga

bool aceso = true;
gpio_set_level(GPIO_NUM_2, aceso);   // bool vira 1 ou 0
```

---

**Definindo o nível antes de virar saída**

Um relé ativado em nível baixo liga por um instante se o pino virar saída antes de receber o `1`. Escrever o nível primeiro evita esse pulso:

```c
gpio_set_level(GPIO_NUM_26, 1);                     // relé desligado
gpio_set_direction(GPIO_NUM_26, GPIO_MODE_OUTPUT);  // vira saída já em 1
```

> Para gerar sinais rápidos e precisos, como PWM, não use `gpio_set_level` em loop. O tempo entre chamadas varia com as interrupções e com as outras tasks. Use o LEDC (ver `../../ledc/ledc.md`)
