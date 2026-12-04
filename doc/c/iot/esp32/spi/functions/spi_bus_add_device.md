**spi_bus_add_device**

> `driver/spi_master.h` — componente `esp_driver_spi`

O `spi_bus_add_device` registra um dispositivo em um barramento SPI já inicializado, com o seu pino de CS, a velocidade do clock e o modo, e devolve o handle usado em todas as transações com esse dispositivo

```c
#include "driver/spi_master.h"

esp_err_t spi_bus_add_device(spi_host_device_t host_id,
                             const spi_device_interface_config_t *dev_config,
                             spi_device_handle_t *handle);
```

- `host_id`: o host passado antes para o `spi_bus_initialize`

- `dev_config`: CS, velocidade, modo e tamanho da fila do dispositivo

- `handle`: onde o handle do dispositivo é escrito

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, `ESP_ERR_NOT_FOUND` quando o host já tem o máximo de 3 dispositivos com CS por hardware, ou `ESP_ERR_NO_MEM`

> O driver controla o CS sozinho: desce no início de cada transação e sobe no fim

---

**Campos da configuração**

| Campo | O que define |
|-------|--------------|
| `clock_speed_hz` | a frequência do clock em Hz |
| `mode` | o modo SPI, de `0` a `3` |
| `spics_io_num` | o pino de CS, ou `-1` para controlar o CS no código |
| `queue_size` | quantas transações podem ficar na fila |
| `command_bits`, `address_bits` | bits de comando e endereço enviados antes dos dados, `0` para não usar |
| `flags` | opções como `SPI_DEVICE_HALFDUPLEX` |

```c
spi_device_interface_config_t cfg = {
    .clock_speed_hz = 1000000,
    .mode = 0,
    .spics_io_num = GPIO_NUM_5,
    .queue_size = 4,
};
spi_device_handle_t sensor;
ESP_ERROR_CHECK(spi_bus_add_device(SPI3_HOST, &cfg, &sensor));
```

> O driver ajusta a velocidade para a frequência mais próxima que o clock do periférico consegue gerar. Um pedido de `1 MHz` vira exatamente `1 MHz`, mas valores quebrados podem ficar um pouco abaixo
