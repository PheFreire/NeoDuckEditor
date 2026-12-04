**esp_wifi_start**

> `esp_wifi.h` — componente `esp_wifi`

O `esp_wifi_start` liga o rádio no modo e com a configuração escolhidos, e publica o evento `WIFI_EVENT_STA_START` na estação ou `WIFI_EVENT_AP_START` no ponto de acesso

```c
#include "esp_wifi.h"

esp_err_t esp_wifi_start(void);
```

---

> Devolve `ESP_OK`, `ESP_ERR_WIFI_NOT_INIT`, `ESP_ERR_NO_MEM`, ou outro erro do driver

> Na estação, **não** conecta sozinho. A conexão começa com `esp_wifi_connect`, normalmente chamado no handler do `WIFI_EVENT_STA_START`

> No ponto de acesso, a rede já fica visível logo depois

---

```c
ESP_ERROR_CHECK(esp_wifi_set_mode(WIFI_MODE_STA));
ESP_ERROR_CHECK(esp_wifi_set_config(WIFI_IF_STA, &cfg));
ESP_ERROR_CHECK(esp_wifi_start());   // depois disso, chega o WIFI_EVENT_STA_START
```

> Registre o handler de `WIFI_EVENT` antes do `esp_wifi_start`. Sem ele, ninguém chama o `esp_wifi_connect` e o ESP32 fica com o rádio ligado sem conectar (ver `../connection-flow.md`)
