**nvs_set_str**

> `nvs.h` — componente `nvs_flash`

O `nvs_set_str` grava uma string terminada em `\0` em uma chave de um namespace aberto, guardando o texto inteiro junto com o terminador

```c
#include "nvs.h"

esp_err_t nvs_set_str(nvs_handle_t handle, const char *key, const char *value);
```

- `handle`: o handle aberto em `NVS_READWRITE`

- `key`: o nome da chave

- `value`: a string

---

> Devolve `ESP_OK`, `ESP_ERR_NVS_READ_ONLY`, `ESP_ERR_NVS_INVALID_NAME`, `ESP_ERR_NVS_NOT_ENOUGH_SPACE` ou `ESP_ERR_NVS_VALUE_TOO_LONG` para strings maiores que cerca de 4000 bytes

---

```c
ESP_ERROR_CHECK(nvs_set_str(nvs, "nome", "estufa-01"));
ESP_ERROR_CHECK(nvs_set_str(nvs, "servidor", "http://192.168.0.10:8080"));
ESP_ERROR_CHECK(nvs_commit(nvs));
```

> A NVS não criptografa nada por padrão. Senhas e tokens gravados nela podem ser lidos por quem tiver acesso à placa e ao `esptool.py`. O ESP-IDF tem criptografia de NVS configurável no `menuconfig` para esses casos
