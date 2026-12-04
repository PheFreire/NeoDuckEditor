**nvs_get_blob**

> `nvs.h` — componente `nvs_flash`

O `nvs_get_blob` lê um bloco de bytes de uma chave para um buffer do programa, e também informa o tamanho gravado quando chamado sem buffer

```c
#include "nvs.h"

esp_err_t nvs_get_blob(nvs_handle_t handle, const char *key, void *out_value, size_t *length);
```

- `handle`: o handle aberto

- `key`: o nome da chave

- `out_value`: o buffer de destino, ou `NULL` para só descobrir o tamanho

- `length`: na entrada, o tamanho do buffer. Na saída, o tamanho do blob

---

> Devolve `ESP_OK`, `ESP_ERR_NVS_NOT_FOUND`, `ESP_ERR_NVS_TYPE_MISMATCH`, ou `ESP_ERR_NVS_INVALID_LENGTH` se o buffer for menor que o blob

---

```c
Config cfg = { .versao = 1, .offset_temperatura = 0.0f, .intervalo_s = 60 };   // padrão
size_t tam = sizeof(cfg);

esp_err_t err = nvs_get_blob(nvs, "config", &cfg, &tam);

if (err == ESP_OK && (tam != sizeof(cfg) || cfg.versao != 1)) {
    ESP_LOGW(TAG, "config de outra versão do firmware, usando padrão");
    cfg = (Config){ .versao = 1, .offset_temperatura = 0.0f, .intervalo_s = 60 };
}
```

> Conferir o `tam` devolvido contra o `sizeof` da struct é a forma mais simples de perceber que o blob foi gravado por um firmware com outra versão da struct
