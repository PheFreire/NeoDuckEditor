**esp_vfs_fat_info**

> `esp_vfs_fat.h` — componente `fatfs`

O `esp_vfs_fat_info` consulta o tamanho total e o espaço livre de um sistema de arquivos FAT montado no VFS, devolvendo os dois valores em bytes, e é a forma de saber se ainda cabe mais um arquivo antes de gravar

```c
#include "esp_vfs_fat.h"

esp_err_t esp_vfs_fat_info(const char *base_path, uint64_t *out_total_bytes, uint64_t *out_free_bytes);
```

- `base_path`: o caminho de montagem, como `"/sdcard"`

- `out_total_bytes`: onde o tamanho total é escrito

- `out_free_bytes`: onde o espaço livre é escrito

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_STATE` quando nada está montado nesse caminho

> Na primeira chamada depois da montagem, o FAT pode precisar percorrer a tabela inteira para contar os clusters livres. Em cartões grandes isso leva alguns segundos

---

```c
uint64_t total, livre;
ESP_ERROR_CHECK(esp_vfs_fat_info("/sdcard", &total, &livre));
ESP_LOGI(TAG, "%llu MB livres de %llu MB", livre / (1024 * 1024), total / (1024 * 1024));
```

---

**Liberando espaço**

```c
#define LIVRE_MINIMO (100ULL * 1024 * 1024)   // 100 MB

uint64_t total, livre;
esp_vfs_fat_info("/sdcard", &total, &livre);
if (livre < LIVRE_MINIMO) {
    apagar_arquivo_mais_antigo("/sdcard/logs");   // percorre a pasta com readdir e usa unlink
}
```

> A listagem e o `unlink` estão em `../files.md`
