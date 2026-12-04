**i2c_master_receive**

> `driver/i2c_master.h` — componente `esp_driver_i2c`

O `i2c_master_receive` lê uma quantidade de bytes de um dispositivo I2C em uma transação só de leitura, usado com dispositivos que entregam os dados sem precisar escolher um registrador antes

```c
#include "driver/i2c_master.h"

esp_err_t i2c_master_receive(i2c_master_dev_handle_t i2c_dev,
                             uint8_t *read_buffer, size_t read_size,
                             int xfer_timeout_ms);
```

- `i2c_dev`: o handle do dispositivo

- `read_buffer`: onde gravar os bytes lidos

- `read_size`: quantos bytes ler

- `xfer_timeout_ms`: tempo limite em milissegundos, ou `-1` para esperar para sempre

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, `ESP_ERR_TIMEOUT`, ou `ESP_ERR_INVALID_STATE` quando o dispositivo não respondeu

---

```c
// sensor que mede quando recebe um comando e depois entrega 6 bytes
uint8_t medir = 0xAC;
i2c_master_transmit(sensor, &medir, 1, 100);

vTaskDelay(pdMS_TO_TICKS(80));                 // tempo de medição do sensor

uint8_t resposta[6];
ESP_ERROR_CHECK(i2c_master_receive(sensor, resposta, sizeof(resposta), 100));
```

> Para ler um registrador, que é o caso mais comum, use o `i2c_master_transmit_receive`, que envia o número do registrador e lê a resposta sem soltar o barramento no meio (ver `i2c_master_transmit_receive.md`)
