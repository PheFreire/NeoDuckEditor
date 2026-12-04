**nvs_set_i32**

> `nvs.h` — componente `nvs_flash`

O `nvs_set_i32` grava um inteiro de 32 bits com sinal em uma chave de um namespace aberto, criando a chave se ela não existir ou substituindo o valor se existir

```c
#include "nvs.h"

esp_err_t nvs_set_i32(nvs_handle_t handle, const char *key, int32_t value);
```

- `handle`: o handle aberto em `NVS_READWRITE`

- `key`: o nome da chave, até 15 caracteres

- `value`: o valor

---

> Devolve `ESP_OK`, `ESP_ERR_NVS_READ_ONLY` se o handle foi aberto em `NVS_READONLY`, `ESP_ERR_NVS_INVALID_NAME`, `ESP_ERR_NVS_KEY_TOO_LONG` ou `ESP_ERR_NVS_NOT_ENOUGH_SPACE`

> Gravar o mesmo valor que já está salvo não escreve na flash de novo

---

```c
ESP_ERROR_CHECK(nvs_set_i32(nvs, "intervalo_s", 60));
ESP_ERROR_CHECK(nvs_commit(nvs));
```

---

**Outros tamanhos**

| Função | Tipo |
|--------|------|
| `nvs_set_i8`, `nvs_set_u8` | `int8_t`, `uint8_t` |
| `nvs_set_i16`, `nvs_set_u16` | `int16_t`, `uint16_t` |
| `nvs_set_i32`, `nvs_set_u32` | `int32_t`, `uint32_t` |
| `nvs_set_i64`, `nvs_set_u64` | `int64_t`, `uint64_t` |

- Todas funcionam do mesmo jeito. O tipo usado na gravação precisa ser o mesmo na leitura

> Não existe `nvs_set_float`. Para um `float`, grave como blob com `nvs_set_blob(nvs, "temp", &temp, sizeof(temp))` (ver `nvs_set_blob.md`)
