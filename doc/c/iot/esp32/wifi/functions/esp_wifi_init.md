**esp_wifi_init**

> `esp_wifi.h` — componente `esp_wifi`

O `esp_wifi_init` inicia o driver do Wi-Fi, alocando os buffers, criando a task do Wi-Fi e carregando a calibração do rádio, a partir de uma configuração que quase sempre é a padrão

```c
#include "esp_wifi.h"

esp_err_t esp_wifi_init(const wifi_init_config_t *config);
```

- `config`: ponteiro para a configuração do driver, normalmente criada com a macro `WIFI_INIT_CONFIG_DEFAULT()`

---

> Devolve `ESP_OK`, `ESP_ERR_NO_MEM`, ou outro erro se a NVS não foi iniciada

> Cria a task do Wi-Fi com prioridade `23` no núcleo `0`

> Usa cerca de 50 KB de heap

---

```c
wifi_init_config_t cfg = WIFI_INIT_CONFIG_DEFAULT();
ESP_ERROR_CHECK(esp_wifi_init(&cfg));
```

> A macro `WIFI_INIT_CONFIG_DEFAULT()` lê várias opções do `sdkconfig`. Para mudar buffers e outras configurações do driver, use o `menuconfig` em `Component config` e `Wi-Fi`, em vez de editar a struct
