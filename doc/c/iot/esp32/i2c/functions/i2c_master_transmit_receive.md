**i2c_master_transmit_receive**

> `driver/i2c_master.h` — componente `esp_driver_i2c`

O `i2c_master_transmit_receive` escreve bytes em um dispositivo e, na mesma transação, lê a resposta, usando um START repetido entre as duas partes para o barramento não ser liberado no meio, que é a forma padrão de ler registradores de sensores

```c
#include "driver/i2c_master.h"

esp_err_t i2c_master_transmit_receive(i2c_master_dev_handle_t i2c_dev,
                                      const uint8_t *write_buffer, size_t write_size,
                                      uint8_t *read_buffer, size_t read_size,
                                      int xfer_timeout_ms);
```

- `i2c_dev`: o handle do dispositivo

- `write_buffer`, `write_size`: os bytes a enviar, normalmente o número do registrador

- `read_buffer`, `read_size`: onde gravar e quantos bytes ler

- `xfer_timeout_ms`: tempo limite em milissegundos

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, `ESP_ERR_TIMEOUT`, ou `ESP_ERR_INVALID_STATE` quando o dispositivo não respondeu

---

**Lendo vários registradores seguidos**

A maioria dos sensores avança o registrador sozinha a cada byte lido, então vários valores são lidos de uma vez a partir do primeiro:

```c
// 6 bytes a partir do registrador 0x3B: eixo X, Y e Z, 2 bytes cada
uint8_t reg = 0x3B;
uint8_t bruto[6];

ESP_ERROR_CHECK(i2c_master_transmit_receive(sensor, &reg, 1, bruto, 6, 100));

int16_t x = (int16_t)((bruto[0] << 8) | bruto[1]);   // byte alto primeiro
int16_t y = (int16_t)((bruto[2] << 8) | bruto[3]);
int16_t z = (int16_t)((bruto[4] << 8) | bruto[5]);
```

> A ordem dos bytes de um valor de 16 bits muda de um sensor para outro, alto primeiro ou baixo primeiro. Confira no datasheet antes de juntar os bytes
