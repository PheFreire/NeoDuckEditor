**i2c_new_master_bus**

> `driver/i2c_master.h` — componente `esp_driver_i2c`

O `i2c_new_master_bus` cria um barramento I2C com o ESP32 como mestre, configurando os pinos SDA e SCL e a porta de hardware, e devolve o handle usado para registrar os dispositivos

```c
#include "driver/i2c_master.h"

esp_err_t i2c_new_master_bus(const i2c_master_bus_config_t *bus_config,
                             i2c_master_bus_handle_t *ret_bus_handle);
```

- `bus_config`: ponteiro para a configuração do barramento

- `ret_bus_handle`: onde gravar o handle criado

```c
typedef struct {
    i2c_port_num_t i2c_port;          // I2C_NUM_0, I2C_NUM_1 ou -1 para escolher sozinho
    gpio_num_t sda_io_num;            // pino SDA
    gpio_num_t scl_io_num;            // pino SCL
    i2c_clock_source_t clk_source;    // I2C_CLK_SRC_DEFAULT
    uint8_t glitch_ignore_cnt;        // filtro de ruído, 7 é o valor dos exemplos
    int intr_priority;                // 0 para o padrão
    size_t trans_queue_depth;         // 0 para transações síncronas
    struct {
        uint32_t enable_internal_pullup : 1;   // liga o pull-up interno nos dois pinos
    } flags;
} i2c_master_bus_config_t;
```

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, `ESP_ERR_NO_MEM`, ou `ESP_ERR_NOT_FOUND` se a porta já estiver em uso

> O ESP32 tem duas portas I2C. Dois barramentos podem existir ao mesmo tempo, em pinos diferentes

---

```c
i2c_master_bus_config_t cfg = {
    .i2c_port = -1,                        // qualquer porta livre
    .sda_io_num = GPIO_NUM_21,
    .scl_io_num = GPIO_NUM_22,
    .clk_source = I2C_CLK_SRC_DEFAULT,
    .glitch_ignore_cnt = 7,
    .flags.enable_internal_pullup = true,
};

static i2c_master_bus_handle_t bus;
ESP_ERROR_CHECK(i2c_new_master_bus(&cfg, &bus));
```

> A velocidade do clock não é escolhida aqui. Cada dispositivo define a sua no `i2c_master_bus_add_device`, e o driver ajusta a cada transação (ver `i2c_master_bus_add_device.md`)
