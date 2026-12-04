**i2c_master_bus_rm_device**

> `driver/i2c_master.h` — componente `esp_driver_i2c`

O `i2c_master_bus_rm_device` remove um dispositivo do barramento I2C e libera o handle dele, sem afetar os outros dispositivos do mesmo barramento

```c
#include "driver/i2c_master.h"

esp_err_t i2c_master_bus_rm_device(i2c_master_dev_handle_t handle);
```

- `handle`: o handle do dispositivo

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` com handle inválido

---

```c
i2c_master_bus_rm_device(sensor);
sensor = NULL;
```

> Todos os dispositivos precisam ser removidos antes de apagar o barramento com `i2c_del_master_bus` (ver `i2c_del_master_bus.md`)
