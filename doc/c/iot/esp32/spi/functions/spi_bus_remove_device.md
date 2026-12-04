**spi_bus_remove_device**

> `driver/spi_master.h` — componente `esp_driver_spi`

O `spi_bus_remove_device` tira um dispositivo do barramento SPI, liberando o seu pino de CS e a memória que o driver reservava para ele, e é obrigatório para todos os dispositivos antes de liberar o host com o `spi_bus_free`

```c
#include "driver/spi_master.h"

esp_err_t spi_bus_remove_device(spi_device_handle_t handle);
```

- `handle`: o dispositivo, que fica inválido depois da chamada

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, ou `ESP_ERR_INVALID_STATE` quando ainda existem transações na fila do dispositivo

---

```c
ESP_ERROR_CHECK(spi_bus_remove_device(sensor));
ESP_ERROR_CHECK(spi_bus_free(SPI3_HOST));
```

> O cartão SD montado com o `esp_vfs_fat_sdspi_mount` é um dispositivo do barramento, mas quem o remove é o `esp_vfs_fat_sdcard_unmount`, e não o código (ver `../../storage/functions/esp_vfs_fat_sdcard_unmount.md`)
