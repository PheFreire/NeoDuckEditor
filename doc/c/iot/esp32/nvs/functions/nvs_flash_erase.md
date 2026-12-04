**nvs_flash_erase**

> `nvs_flash.h` — componente `nvs_flash`

O `nvs_flash_erase` apaga a partição NVS padrão inteira, removendo todos os namespaces e chaves, inclusive os dados do Wi-Fi

```c
#include "nvs_flash.h"

esp_err_t nvs_flash_erase(void);
```

---

> Devolve `ESP_OK`, ou `ESP_ERR_NOT_FOUND` se não existe partição NVS

> Precisa de um `nvs_flash_init` depois, antes de usar a NVS de novo

---

```c
// reset de fábrica: segura o botão por 5 s no boot
if (botao_segurado_por(5000)) {
    ESP_LOGW(TAG, "restaurando configurações de fábrica");
    nvs_flash_deinit();
    nvs_flash_erase();
    esp_restart();
}
```

> Para apagar só os dados de um namespace, sem tocar nos outros, use o `nvs_erase_all(handle)` seguido de `nvs_commit`
