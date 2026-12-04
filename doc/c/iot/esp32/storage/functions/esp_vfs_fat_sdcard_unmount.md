**esp_vfs_fat_sdcard_unmount**

> `esp_vfs_fat.h` — componente `fatfs`

O `esp_vfs_fat_sdcard_unmount` desmonta o sistema de arquivos de um cartão SD, remove o caminho do VFS, tira o cartão do barramento SPI e libera a memória da montagem, deixando o cartão em um estado seguro para ser removido

```c
#include "esp_vfs_fat.h"

esp_err_t esp_vfs_fat_sdcard_unmount(const char *base_path, sdmmc_card_t *card);
```

- `base_path`: o mesmo caminho usado na montagem

- `card`: o ponteiro devolvido pelo `esp_vfs_fat_sdspi_mount`

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` quando o caminho ou o cartão não correspondem a uma montagem

> Feche todos os arquivos antes. Um `FILE *` aberto no momento da desmontagem perde os dados ainda não gravados

> Não libera o barramento SPI. Para isso, chame o `spi_bus_free` depois (ver `../../spi/functions/spi_bus_free.md`)

---

```c
fclose(f);
ESP_ERROR_CHECK(esp_vfs_fat_sdcard_unmount("/sdcard", cartao));
ESP_ERROR_CHECK(spi_bus_free(SPI3_HOST));
cartao = NULL;
```

---

**Removendo o cartão com a placa ligada**

Tirar o cartão no meio de uma escrita corrompe o arquivo e às vezes o sistema de arquivos inteiro. Um botão de ejetar resolve:

```c
// na task que trata o botão
ESP_LOGI(TAG, "desmontando, aguarde");
fechar_arquivos_abertos();
esp_vfs_fat_sdcard_unmount("/sdcard", cartao);
gpio_set_level(PINO_LED, 1);   // LED aceso: pode remover
```

> Em projetos que ficam ligados direto, o mais simples é gravar com `fclose` ou `fsync` a cada registro. Assim o cartão pode ser removido entre duas gravações sem perder o que já foi escrito
