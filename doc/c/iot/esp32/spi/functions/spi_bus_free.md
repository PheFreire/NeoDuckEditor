**spi_bus_free**

> `driver/spi_master.h` — componente `esp_driver_spi`

O `spi_bus_free` libera um host SPI inicializado pelo `spi_bus_initialize`, soltando os pinos do barramento e o canal de DMA, e só funciona depois que todos os dispositivos desse host foram removidos

```c
#include "driver/spi_master.h"

esp_err_t spi_bus_free(spi_host_device_t host_id);
```

- `host_id`: o host a liberar

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_STATE` quando o host não foi inicializado ou ainda tem dispositivos registrados

---

```c
ESP_ERROR_CHECK(esp_vfs_fat_sdcard_unmount("/sdcard", cartao));   // remove o cartão do barramento
ESP_ERROR_CHECK(spi_bus_free(SPI3_HOST));                           // agora o host está vazio
```

> Em um firmware que usa o barramento até desligar, o `spi_bus_free` nunca precisa ser chamado. Ele importa quando os pinos vão ser reaproveitados para outra função, ou antes de um deep sleep com o cartão removido da alimentação
