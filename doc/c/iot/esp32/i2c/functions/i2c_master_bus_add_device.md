**i2c_master_bus_add_device**

> `driver/i2c_master.h` — componente `esp_driver_i2c`

O `i2c_master_bus_add_device` registra um dispositivo em um barramento I2C com o endereço e a velocidade de clock dele, devolvendo o handle usado em todas as transmissões para esse dispositivo

```c
#include "driver/i2c_master.h"

esp_err_t i2c_master_bus_add_device(i2c_master_bus_handle_t bus_handle,
                                    const i2c_device_config_t *dev_config,
                                    i2c_master_dev_handle_t *ret_handle);
```

- `bus_handle`: o handle do barramento

- `dev_config`: ponteiro para a configuração do dispositivo

- `ret_handle`: onde gravar o handle do dispositivo

```c
typedef struct {
    i2c_addr_bit_len_t dev_addr_length;   // I2C_ADDR_BIT_LEN_7, o normal
    uint16_t device_address;              // o endereço, como 0x68
    uint32_t scl_speed_hz;                // 100000 ou 400000
    uint32_t scl_wait_us;                 // 0 para o padrão
    // ... flags
} i2c_device_config_t;
```

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG` ou `ESP_ERR_NO_MEM`

> Não testa se o dispositivo existe. Um endereço errado só aparece como erro na primeira transmissão

---

```c
i2c_device_config_t cfg_display = {
    .dev_addr_length = I2C_ADDR_BIT_LEN_7,
    .device_address = 0x3C,
    .scl_speed_hz = 400000,
};
i2c_master_dev_handle_t display;
ESP_ERROR_CHECK(i2c_master_bus_add_device(bus, &cfg_display, &display));
```

| Velocidade | Nome | Uso |
|------------|------|-----|
| `100000` | standard mode | qualquer dispositivo, fios mais longos |
| `400000` | fast mode | displays e sensores rápidos, fios curtos |

> Use a menor velocidade suportada por todos os dispositivos do barramento enquanto testa. Subir para 400 kHz é a última otimização, depois que tudo funciona
