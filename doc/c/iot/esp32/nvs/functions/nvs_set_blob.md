**nvs_set_blob**

> `nvs.h` — componente `nvs_flash`

O `nvs_set_blob` grava um bloco de bytes de tamanho qualquer em uma chave, sem interpretar o conteúdo, sendo a forma de guardar structs, arrays e tipos sem função própria, como `float`

```c
#include "nvs.h"

esp_err_t nvs_set_blob(nvs_handle_t handle, const char *key, const void *value, size_t length);
```

- `handle`: o handle aberto em `NVS_READWRITE`

- `key`: o nome da chave

- `value`: ponteiro para os bytes

- `length`: quantos bytes gravar

---

> Devolve `ESP_OK`, `ESP_ERR_NVS_READ_ONLY`, `ESP_ERR_NVS_INVALID_NAME`, `ESP_ERR_NVS_NOT_ENOUGH_SPACE` ou `ESP_ERR_NVS_VALUE_TOO_LONG`

---

```c
typedef struct {
    uint8_t versao;
    float offset_temperatura;
    int32_t intervalo_s;
} Config;

Config cfg = { .versao = 1, .offset_temperatura = -0.8f, .intervalo_s = 60 };

ESP_ERROR_CHECK(nvs_set_blob(nvs, "config", &cfg, sizeof(cfg)));
ESP_ERROR_CHECK(nvs_commit(nvs));
```

> Uma struct gravada como blob depende do layout em memória, incluindo o padding (ver `doc/c/types/struct/padding.md`). Mudar a struct em uma versão nova do firmware faz o blob antigo ser lido errado. Um campo `versao` no início permite detectar e converter
