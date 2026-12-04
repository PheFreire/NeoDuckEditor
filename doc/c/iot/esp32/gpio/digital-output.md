**Saída digital**

> `driver/gpio.h` — componente `esp_driver_gpio`

Um pino configurado como saída digital é controlado pelo programa, que escolhe se ele fica em `3.3 V` ou `0 V` com `gpio_set_level`, sendo usado para acender LEDs, acionar relés por meio de transistores e enviar sinais para outros circuitos

---

```c
gpio_config_t cfg = {
    .pin_bit_mask = 1ULL << GPIO_NUM_2,
    .mode = GPIO_MODE_OUTPUT,
};
ESP_ERROR_CHECK(gpio_config(&cfg));

gpio_set_level(GPIO_NUM_2, 1);   // 3.3 V
gpio_set_level(GPIO_NUM_2, 0);   // 0 V
```

---

**Ligando um LED**

```text
GPIO 2 ──── resistor 220 ohms ────►|──── GND
                                   LED
```

- Sem o resistor, a corrente passa do limite do pino e pode queimar o LED ou o GPIO

- A perna maior do LED vai para o lado do resistor, e a menor no `GND`

---

**Modos de saída**

| Modo | Comportamento | Uso |
|------|---------------|-----|
| `GPIO_MODE_OUTPUT` | empurra `3.3 V` ou puxa `0 V` | LED, transistor, sinal digital |
| `GPIO_MODE_INPUT_OUTPUT` | saída que também pode ser lida | ler de volta o que foi escrito |
| `GPIO_MODE_OUTPUT_OD` | open drain, só puxa para `0 V`, solto no `1` | barramentos compartilhados, nível diferente de 3.3 V |
| `GPIO_MODE_INPUT_OUTPUT_OD` | open drain que também pode ser lido | barramentos como o 1-Wire |

- Com `GPIO_MODE_OUTPUT`, o `gpio_get_level` sempre devolve `0`, porque a parte de entrada do pino fica desligada. Para ler o estado atual de uma saída, use `GPIO_MODE_INPUT_OUTPUT`

---

**Invertendo um LED**

```c
gpio_config_t cfg = {
    .pin_bit_mask = 1ULL << GPIO_NUM_2,
    .mode = GPIO_MODE_INPUT_OUTPUT,   // permite ler o nível atual
};
gpio_config(&cfg);

gpio_set_level(GPIO_NUM_2, !gpio_get_level(GPIO_NUM_2));   // inverte
```

> Os pinos `34` a `39` não têm saída. Configurá-los como `GPIO_MODE_OUTPUT` faz o `gpio_config` devolver `ESP_ERR_INVALID_ARG` (ver `../concepts/pinout.md`)
