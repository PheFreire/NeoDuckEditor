**nvs_get_i32**

> `nvs.h` — componente `nvs_flash`

O `nvs_get_i32` lê um inteiro de 32 bits com sinal de uma chave de um namespace aberto, deixando a variável de destino intocada se a chave não existir

```c
#include "nvs.h"

esp_err_t nvs_get_i32(nvs_handle_t handle, const char *key, int32_t *out_value);
```

- `handle`: o handle aberto

- `key`: o nome da chave

- `out_value`: onde gravar o valor lido

---

> Devolve `ESP_OK`, `ESP_ERR_NVS_NOT_FOUND` se a chave não existe, ou `ESP_ERR_NVS_TYPE_MISMATCH` se a chave guarda outro tipo

> Com `ESP_ERR_NVS_NOT_FOUND`, o `out_value` não é alterado

---

**Valor padrão**

Como o destino não muda quando a chave não existe, iniciar a variável com o padrão resolve a primeira execução:

```c
int32_t intervalo = 60;   // padrão
esp_err_t err = nvs_get_i32(nvs, "intervalo_s", &intervalo);

if (err != ESP_OK && err != ESP_ERR_NVS_NOT_FOUND) {
    ESP_LOGE(TAG, "erro lendo intervalo: %s", esp_err_to_name(err));
}
// intervalo é o valor salvo ou 60
```

> As variações `nvs_get_u8`, `nvs_get_i16` e as outras seguem a mesma regra. Ler com `nvs_get_u32` uma chave gravada com `nvs_set_i32` devolve `ESP_ERR_NVS_TYPE_MISMATCH`
