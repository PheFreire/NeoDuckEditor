**esp_vfs_fat_sdcard_format**

> `esp_vfs_fat.h` — componente `fatfs`

O `esp_vfs_fat_sdcard_format` formata em FAT um cartão SD já montado, apagando todos os arquivos e criando um sistema de arquivos vazio, e depois remonta o cartão no mesmo caminho, pronto para uso

```c
#include "esp_vfs_fat.h"

esp_err_t esp_vfs_fat_sdcard_format(const char *base_path, sdmmc_card_t *card);
```

- `base_path`: o caminho de montagem

- `card`: o ponteiro devolvido pelo `esp_vfs_fat_sdspi_mount`

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_STATE` quando o cartão não está montado, ou `ESP_FAIL` quando a formatação falha

> Apaga **tudo** no cartão, sem confirmação. Use só por uma ação explícita do usuário

> O tamanho do cluster vem do `allocation_unit_size` usado na montagem

---

```c
// formata só se o botão BOOT estiver apertado durante o boot
if (gpio_get_level(GPIO_NUM_0) == 0) {
    ESP_LOGW(TAG, "formatando o cartão");
    ESP_ERROR_CHECK(esp_vfs_fat_sdcard_format("/sdcard", cartao));
}
```

> Um cartão que nem monta, com `ESP_FAIL` na montagem, não pode ser formatado por essa função, porque ela exige o cartão montado. Formate no computador, em FAT32
