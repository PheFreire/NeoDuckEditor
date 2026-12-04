**i2c**

> `driver/i2c_master.h` — componente `esp_driver_i2c`

O I2C é um barramento de comunicação de dois fios, SDA para os dados e SCL para o clock, onde o ESP32 como mestre conversa com vários dispositivos escravos ligados nos mesmos fios, cada um identificado por um endereço de 7 bits, e é o meio mais comum para ler sensores e controlar displays pequenos

```c
#include "driver/i2c_master.h"

#define PINO_SDA GPIO_NUM_21
#define PINO_SCL GPIO_NUM_22
#define ENDERECO_SENSOR 0x68

void app_main(void)
{
    i2c_master_bus_config_t cfg_bus = {
        .i2c_port = I2C_NUM_0,
        .sda_io_num = PINO_SDA,
        .scl_io_num = PINO_SCL,
        .clk_source = I2C_CLK_SRC_DEFAULT,
        .glitch_ignore_cnt = 7,
        .flags.enable_internal_pullup = true,
    };
    i2c_master_bus_handle_t bus;
    ESP_ERROR_CHECK(i2c_new_master_bus(&cfg_bus, &bus));

    i2c_device_config_t cfg_sensor = {
        .dev_addr_length = I2C_ADDR_BIT_LEN_7,
        .device_address = ENDERECO_SENSOR,
        .scl_speed_hz = 100000,
    };
    i2c_master_dev_handle_t sensor;
    ESP_ERROR_CHECK(i2c_master_bus_add_device(bus, &cfg_sensor, &sensor));

    uint8_t registrador = 0x75;   // registrador de identificação do sensor
    uint8_t id;
    ESP_ERROR_CHECK(i2c_master_transmit_receive(sensor, &registrador, 1, &id, 1, 100));
    ESP_LOGI(TAG, "id do sensor: 0x%02x", id);
}
```

---

**Ligação**

```text
3.3 V ──┬──────────┬──────────────
     resistor   resistor
     4.7 k      4.7 k
        │          │
ESP32 SDA (21) ────┼────── SDA sensor ────── SDA display
ESP32 SCL (22) ────┴────── SCL sensor ────── SCL display
GND ────────────────────── GND ───────────── GND
```

- Os dois fios precisam de resistores de pull-up. Muitos módulos já trazem os resistores na placa

- O pull-up interno do ESP32 (`enable_internal_pullup`) é fraco e só funciona para fios curtos em 100 kHz. Para 400 kHz ou fios longos, use resistores externos de 4.7 kohms

- Todos os dispositivos ficam nos mesmos dois fios. O endereço diz com qual o mestre está falando

---

**Endereços e registradores**

- Cada dispositivo tem um endereço fixo, escrito no datasheet dele, como `0x68` ou `0x3C`. Alguns permitem escolher entre dois endereços por um pino

- A maioria dos sensores organiza os dados em **registradores**, posições numeradas de memória. Para ler um registrador, o mestre escreve o número dele e depois lê a resposta

```text
ler registrador 0x75:
mestre:  START  endereço+escrita  0x75  START  endereço+leitura           STOP
sensor:                     ACK       ACK                    ACK  dado
```

- Essa sequência de escrever e ler na mesma transação é o `i2c_master_transmit_receive`

---

**Bus e devices**

O driver separa o barramento dos dispositivos. Um bus é criado uma vez e cada dispositivo ganha um handle próprio com o endereço e a velocidade dele:

```text
i2c_new_master_bus          →  i2c_master_bus_handle_t  (pinos, porta)
    ├── i2c_master_bus_add_device  →  i2c_master_dev_handle_t  (endereço 0x68)
    └── i2c_master_bus_add_device  →  i2c_master_dev_handle_t  (endereço 0x3C)
```

| Função | O que faz | Ver |
|--------|-----------|-----|
| `i2c_new_master_bus` | cria o barramento nos pinos escolhidos | `functions/i2c_new_master_bus.md` |
| `i2c_master_probe` | testa se existe um dispositivo em um endereço | `functions/i2c_master_probe.md` |
| `i2c_master_bus_add_device` | registra um dispositivo no barramento | `functions/i2c_master_bus_add_device.md` |
| `i2c_master_transmit` | escreve bytes no dispositivo | `functions/i2c_master_transmit.md` |
| `i2c_master_receive` | lê bytes do dispositivo | `functions/i2c_master_receive.md` |
| `i2c_master_transmit_receive` | escreve e lê na mesma transação | `functions/i2c_master_transmit_receive.md` |
| `i2c_master_bus_rm_device` | remove um dispositivo | `functions/i2c_master_bus_rm_device.md` |
| `i2c_del_master_bus` | remove o barramento | `functions/i2c_del_master_bus.md` |

> Este é o driver novo, disponível a partir do ESP-IDF 5.2. Exemplos antigos usam o `driver/i2c.h` com `i2c_cmd_link_create` e `i2c_master_cmd_begin`, que estão obsoletos e não podem ser misturados com o novo no mesmo programa
