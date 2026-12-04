**Entrada digital**

> `driver/gpio.h` — componente `esp_driver_gpio`

Um pino configurado como entrada digital lê a tensão que está chegando nele e devolve `1` ou `0` no `gpio_get_level`, sendo usado para ler botões, chaves, sensores de presença e qualquer sinal digital vindo de outro circuito

---

**O problema do pino solto**

Um pino de entrada sem nada ligado não está em `0` nem em `1`. Ele flutua, pegando ruído do ambiente, e as leituras mudam sozinhas. Um resistor de pull fixa o nível quando nada está forçando o pino:

```text
pull-up: solto lê 1, apertado lê 0              pull-down: solto lê 0, apertado lê 1

3.3 V                                            3.3 V
  │                                                │
resistor (interno)                               botão
  │                                                │
  ├──── GPIO                                       ├──── GPIO
  │                                                │
botão                                            resistor (interno)
  │                                                │
 GND                                              GND
```

- Com pull-up, o botão liga o pino no `GND`. É a forma mais comum, e o botão `BOOT` da placa funciona assim

- O ESP32 tem resistores de pull de cerca de 45 kohms dentro do chip, ligados pela configuração

- Os pinos `34` a `39` não têm pull interno. Neles, o resistor precisa ser externo, de 10 kohms

---

```c
gpio_config_t cfg = {
    .pin_bit_mask = 1ULL << GPIO_NUM_4,
    .mode = GPIO_MODE_INPUT,
    .pull_up_en = GPIO_PULLUP_ENABLE,
    .pull_down_en = GPIO_PULLDOWN_DISABLE,
};
gpio_config(&cfg);

if (gpio_get_level(GPIO_NUM_4) == 0) {
    ESP_LOGI(TAG, "apertado");
}
```

---

**Bounce**

Um botão mecânico não muda de estado de uma vez. Os contatos batem e voltam por alguns milissegundos, e o pino lê vários `0` e `1` seguidos em um único aperto:

```text
solto ‾‾‾‾‾‾‾‾|_|‾|_|‾|_______________ apertado
              └─ 1 a 20 ms de bounce ─┘
```

A forma mais simples de ignorar o bounce é exigir que o novo estado se mantenha por um tempo:

```c
static void tarefa_botao(void *arg)
{
    int estado = 1;      // solto

    while (1) {
        int leitura = gpio_get_level(GPIO_NUM_4);

        if (leitura != estado) {
            vTaskDelay(pdMS_TO_TICKS(30));                // espera o bounce passar
            if (gpio_get_level(GPIO_NUM_4) == leitura) {  // confirma
                estado = leitura;
                if (estado == 0) {
                    ESP_LOGI(TAG, "apertou");
                }
            }
        }

        vTaskDelay(pdMS_TO_TICKS(10));
    }
}
```

> Ler o pino em loop (polling) é simples e suficiente para botões. Para sinais rápidos, que podem mudar e voltar entre duas leituras, use interrupção (ver `interrupts.md`)
