**i2c_master_probe**

> `driver/i2c_master.h` — componente `esp_driver_i2c`

O `i2c_master_probe` envia só o endereço de um dispositivo no barramento e verifica se alguém responde com ACK, sendo usado para descobrir quais dispositivos estão ligados e para testar a ligação antes de registrar um dispositivo

```c
#include "driver/i2c_master.h"

esp_err_t i2c_master_probe(i2c_master_bus_handle_t bus_handle, uint16_t address,
                           int xfer_timeout_ms);
```

- `bus_handle`: o handle do barramento

- `address`: o endereço a testar

- `xfer_timeout_ms`: tempo limite em milissegundos

---

> Devolve `ESP_OK` se um dispositivo respondeu, `ESP_ERR_NOT_FOUND` se ninguém respondeu, ou `ESP_ERR_TIMEOUT` se o barramento travou, normalmente por falta de pull-up

> Não precisa de `i2c_master_bus_add_device`. Funciona direto no barramento

---

**Scanner de endereços**

```c
static void escanear(i2c_master_bus_handle_t bus)
{
    ESP_LOGI(TAG, "procurando dispositivos...");

    for (uint16_t end = 0x08; end < 0x78; end++) {
        if (i2c_master_probe(bus, end, 50) == ESP_OK) {
            ESP_LOGI(TAG, "encontrado em 0x%02x", end);
        }
    }
}
```

```text
I (320) i2c: procurando dispositivos...
I (340) i2c: encontrado em 0x3c
I (360) i2c: encontrado em 0x68
```

- Os endereços de `0x00` a `0x07` e de `0x78` a `0x7F` são reservados pelo protocolo

> Rodar o scanner é o primeiro passo com um módulo novo. Se nada aparecer, o problema é ligação, alimentação ou pull-up, e não o código do sensor
