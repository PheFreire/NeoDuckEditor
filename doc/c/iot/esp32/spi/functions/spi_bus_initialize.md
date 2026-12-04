**spi_bus_initialize**

> `driver/spi_master.h` — componente `esp_driver_spi`

O `spi_bus_initialize` configura um dos hosts SPI do ESP32 como mestre, ligando os pinos de clock e de dados escolhidos e reservando um canal de DMA, e é chamado uma vez antes de registrar qualquer dispositivo nesse barramento

```c
#include "driver/spi_master.h"

esp_err_t spi_bus_initialize(spi_host_device_t host_id, const spi_bus_config_t *bus_config,
                             spi_dma_chan_t dma_chan);
```

- `host_id`: o host, `SPI2_HOST` ou `SPI3_HOST`

- `bus_config`: os pinos do barramento e o tamanho máximo de uma transação

- `dma_chan`: o canal de DMA, normalmente `SPI_DMA_CH_AUTO`, ou `SPI_DMA_DISABLED` para transações pequenas sem DMA

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG` com pinos ou host inválidos, `ESP_ERR_INVALID_STATE` quando o host já foi inicializado, ou `ESP_ERR_NO_MEM`

> Não liga o pino de CS. Cada dispositivo traz o seu no `spi_bus_add_device` (ver `spi_bus_add_device.md`)

---

**Campos da configuração**

| Campo | O que define |
|-------|--------------|
| `sclk_io_num` | o pino do clock |
| `mosi_io_num` | o pino de saída de dados |
| `miso_io_num` | o pino de entrada de dados, `-1` se nenhum dispositivo responde |
| `quadwp_io_num`, `quadhd_io_num` | usados só no modo de 4 linhas de dados, `-1` no SPI comum |
| `max_transfer_sz` | o maior tamanho de transação em bytes, `0` para o padrão de 4092 bytes com DMA |

```c
spi_bus_config_t cfg = {
    .sclk_io_num = GPIO_NUM_18,
    .mosi_io_num = GPIO_NUM_23,
    .miso_io_num = GPIO_NUM_19,
    .quadwp_io_num = -1,
    .quadhd_io_num = -1,
    .max_transfer_sz = 4096,
};
ESP_ERROR_CHECK(spi_bus_initialize(SPI3_HOST, &cfg, SPI_DMA_CH_AUTO));
```

> Esquecer o `-1` em `quadwp_io_num` e `quadhd_io_num` deixa os dois campos em `0`, que é o GPIO 0. O driver pode passar a configurar o pino de boot do chip como parte do barramento
