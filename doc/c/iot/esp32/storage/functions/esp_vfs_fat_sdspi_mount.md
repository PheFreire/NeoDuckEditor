**esp_vfs_fat_sdspi_mount**

> `esp_vfs_fat.h` — componente `fatfs`

O `esp_vfs_fat_sdspi_mount` inicializa um cartão SD ligado em um barramento SPI já configurado, lê o sistema de arquivos FAT do cartão e o registra no VFS em um caminho escolhido, juntando em uma chamada todas as etapas que deixam o cartão pronto para o `fopen`

```c
#include "esp_vfs_fat.h"
#include "driver/sdspi_host.h"

esp_err_t esp_vfs_fat_sdspi_mount(const char *base_path,
                                  const sdmmc_host_t *host_config_input,
                                  const sdspi_device_config_t *slot_config,
                                  const esp_vfs_fat_mount_config_t *mount_config,
                                  sdmmc_card_t **out_card);
```

- `base_path`: o caminho de montagem, como `"/sdcard"`

- `host_config_input`: a configuração do host, criada com `SDSPI_HOST_DEFAULT()`, com o `slot` igual ao host SPI usado

- `slot_config`: o pino de CS e o host do barramento, criados com `SDSPI_DEVICE_CONFIG_DEFAULT()`

- `mount_config`: as opções da montagem

- `out_card`: onde o ponteiro com as informações do cartão é escrito, usado depois para desmontar

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_STATE` quando o caminho já está montado, `ESP_ERR_NO_MEM`, `ESP_FAIL` quando o cartão não tem um FAT válido, ou os erros do cartão, como `ESP_ERR_TIMEOUT` quando ele não responde

> O barramento SPI precisa ter sido inicializado antes, com o `spi_bus_initialize` (ver `../../spi/functions/spi_bus_initialize.md`)

> Registra o cartão como um dispositivo no barramento. Não chame o `spi_bus_add_device` para ele

---

**Opções da montagem**

| Campo | O que define |
|-------|--------------|
| `format_if_mount_failed` | `true` formata o cartão quando não encontra um FAT. Apaga tudo |
| `max_files` | quantos arquivos podem ficar abertos ao mesmo tempo, cada um ocupa cerca de 1 KB |
| `allocation_unit_size` | o tamanho do cluster usado só ao formatar, `16 * 1024` é um bom valor |

```c
esp_vfs_fat_sdmmc_mount_config_t cfg = {
    .format_if_mount_failed = false,
    .max_files = 5,
    .allocation_unit_size = 16 * 1024,
};

sdmmc_host_t host = SDSPI_HOST_DEFAULT();
host.slot = SPI3_HOST;

sdspi_device_config_t slot = SDSPI_DEVICE_CONFIG_DEFAULT();
slot.gpio_cs = GPIO_NUM_5;
slot.host_id = host.slot;

sdmmc_card_t *cartao;
ESP_ERROR_CHECK(esp_vfs_fat_sdspi_mount("/sdcard", &host, &slot, &cfg, &cartao));
```

- O `esp_vfs_fat_sdmmc_mount_config_t` é o mesmo tipo que o `esp_vfs_fat_mount_config_t`, com outro nome

> Com `format_if_mount_failed` em `true`, um cartão com mau contato que falha na leitura da tabela pode ser formatado e perder todos os dados. Mantenha em `false` em projetos com dados importantes
