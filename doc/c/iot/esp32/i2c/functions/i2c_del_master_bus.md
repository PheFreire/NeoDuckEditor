**i2c_del_master_bus**

> `driver/i2c_master.h` — componente `esp_driver_i2c`

O `i2c_del_master_bus` apaga um barramento I2C, liberando a porta de hardware e os pinos para outro uso

```c
#include "driver/i2c_master.h"

esp_err_t i2c_del_master_bus(i2c_master_bus_handle_t bus_handle);
```

- `bus_handle`: o handle do barramento

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_STATE` se ainda houver dispositivos registrados

---

```c
i2c_master_bus_rm_device(sensor);
i2c_master_bus_rm_device(display);
ESP_ERROR_CHECK(i2c_del_master_bus(bus));
```

> Antes de um deep sleep não é preciso apagar o barramento. O chip reinicia ao acordar e tudo é criado de novo
