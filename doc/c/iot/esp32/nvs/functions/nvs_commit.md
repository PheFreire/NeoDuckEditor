**nvs_commit**

> `nvs.h` — componente `nvs_flash`

O `nvs_commit` garante que todas as escritas feitas em um handle foram gravadas na flash, de forma que sobrevivam a um desligamento logo em seguida

```c
#include "nvs.h"

esp_err_t nvs_commit(nvs_handle_t handle);
```

- `handle`: o handle aberto em `NVS_READWRITE`

---

> Devolve `ESP_OK`, ou um erro de gravação

> A implementação atual grava a cada `nvs_set_...`, mas a API não garante isso. Sem o `nvs_commit`, uma versão futura ou outra implementação pode manter os dados só na RAM

---

```c
nvs_set_i32(nvs, "brilho", 80);
nvs_set_i32(nvs, "volume", 5);
ESP_ERROR_CHECK(nvs_commit(nvs));   // um commit depois de várias escritas
```

> Chame o `nvs_commit` depois de cada conjunto de escritas e antes de qualquer `esp_restart` ou `esp_deep_sleep_start`
