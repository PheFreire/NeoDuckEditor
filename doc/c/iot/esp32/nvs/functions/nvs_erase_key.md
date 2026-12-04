**nvs_erase_key**

> `nvs.h` — componente `nvs_flash`

O `nvs_erase_key` apaga uma chave e o valor dela de um namespace aberto, fazendo leituras seguintes dessa chave devolverem `ESP_ERR_NVS_NOT_FOUND`

```c
#include "nvs.h"

esp_err_t nvs_erase_key(nvs_handle_t handle, const char *key);
```

- `handle`: o handle aberto em `NVS_READWRITE`

- `key`: o nome da chave

---

> Devolve `ESP_OK`, `ESP_ERR_NVS_NOT_FOUND` se a chave não existia, ou `ESP_ERR_NVS_READ_ONLY`

> Como as escritas, precisa de `nvs_commit` para garantir que foi para a flash

---

```c
nvs_erase_key(nvs, "token");   // esquece o token salvo
nvs_commit(nvs);
```

> Para apagar todas as chaves do namespace de uma vez, use o `nvs_erase_all(handle)`
