**esp_wifi_set_mode**

> `esp_wifi.h` — componente `esp_wifi`

O `esp_wifi_set_mode` escolhe se o ESP32 vai funcionar como estação, conectando em uma rede, como ponto de acesso, criando a própria rede, ou como os dois ao mesmo tempo

```c
#include "esp_wifi.h"

esp_err_t esp_wifi_set_mode(wifi_mode_t mode);
```

- `mode`: `WIFI_MODE_STA`, `WIFI_MODE_AP`, `WIFI_MODE_APSTA` ou `WIFI_MODE_NULL`

---

> Devolve `ESP_OK`, `ESP_ERR_WIFI_NOT_INIT` se faltou o `esp_wifi_init`, ou `ESP_ERR_INVALID_ARG`

> Pode ser chamado antes ou depois do `esp_wifi_start`

---

```c
ESP_ERROR_CHECK(esp_wifi_set_mode(WIFI_MODE_STA));
```

> O modo `WIFI_MODE_APSTA` precisa das duas interfaces criadas, com `esp_netif_create_default_wifi_sta` e `esp_netif_create_default_wifi_ap`, e o AP fica obrigatoriamente no mesmo canal da rede em que a estação está conectada
