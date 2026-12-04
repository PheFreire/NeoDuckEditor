**i2c_master_transmit**

> `driver/i2c_master.h` — componente `esp_driver_i2c`

O `i2c_master_transmit` escreve uma sequência de bytes em um dispositivo I2C em uma única transação, usado para enviar comandos e para escrever valores em registradores

```c
#include "driver/i2c_master.h"

esp_err_t i2c_master_transmit(i2c_master_dev_handle_t i2c_dev,
                              const uint8_t *write_buffer, size_t write_size,
                              int xfer_timeout_ms);
```

- `i2c_dev`: o handle do dispositivo

- `write_buffer`: os bytes a enviar

- `write_size`: quantos bytes

- `xfer_timeout_ms`: tempo limite em milissegundos, ou `-1` para esperar para sempre

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, `ESP_ERR_TIMEOUT`, ou `ESP_ERR_INVALID_STATE` quando o dispositivo não respondeu com ACK

> A task fica bloqueada até a transação terminar

---

**Escrevendo em um registrador**

O padrão da maioria dos sensores é enviar o número do registrador seguido do valor:

```c
static esp_err_t escrever_registrador(i2c_master_dev_handle_t dev, uint8_t reg, uint8_t valor)
{
    uint8_t dados[2] = { reg, valor };
    return i2c_master_transmit(dev, dados, sizeof(dados), 100);
}

// tira o sensor do modo de economia, escrevendo 0 no registrador 0x6B
ESP_ERROR_CHECK(escrever_registrador(sensor, 0x6B, 0x00));
```

> O barramento é compartilhado. Se duas tasks usam dispositivos no mesmo bus, o driver serializa as transações, mas sequências de várias transações que precisam ficar juntas pedem um mutex (ver `../../freertos/semaphores.md`)
