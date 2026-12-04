**nvs_open**

> `nvs.h` — componente `nvs_flash`

O `nvs_open` abre um namespace da NVS para leitura ou leitura e escrita, criando o namespace se ele não existir e o modo permitir, e devolve o handle usado pelas funções de leitura e gravação

```c
#include "nvs.h"

esp_err_t nvs_open(const char *namespace_name, nvs_open_mode_t open_mode, nvs_handle_t *out_handle);
```

- `namespace_name`: o nome do namespace, até 15 caracteres

- `open_mode`: `NVS_READONLY` ou `NVS_READWRITE`

- `out_handle`: onde gravar o handle

---

> Devolve `ESP_OK`, `ESP_ERR_NVS_NOT_INITIALIZED` se faltou o `nvs_flash_init`, `ESP_ERR_NVS_NOT_FOUND` se o namespace não existe e o modo é `NVS_READONLY`, ou `ESP_ERR_NVS_INVALID_NAME` com nome inválido

---

```c
nvs_handle_t nvs;
esp_err_t err = nvs_open("config", NVS_READONLY, &nvs);

if (err == ESP_ERR_NVS_NOT_FOUND) {
    ESP_LOGI(TAG, "primeira vez, usando padrões");
    usar_configuracao_padrao();
} else if (err == ESP_OK) {
    carregar_configuracao(nvs);
    nvs_close(nvs);
}
```

> Abrir em `NVS_READONLY` um namespace que nunca recebeu nenhuma chave falha com `ESP_ERR_NVS_NOT_FOUND`. Na primeira execução do firmware isso é normal, e o programa precisa tratar como "sem configuração"
