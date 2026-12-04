**esp_wifi_set_config**

> `esp_wifi.h` — componente `esp_wifi`

O `esp_wifi_set_config` define a configuração de uma interface Wi-Fi, que na estação é o nome da rede, a senha e o nível mínimo de segurança aceito, e no ponto de acesso é o nome e a senha da rede criada

```c
#include "esp_wifi.h"

esp_err_t esp_wifi_set_config(wifi_interface_t interface, wifi_config_t *conf);
```

- `interface`: `WIFI_IF_STA` para a estação ou `WIFI_IF_AP` para o ponto de acesso

- `conf`: ponteiro para a configuração. É uma `union` com os campos `.sta` e `.ap`

```c
typedef union {
    wifi_ap_config_t ap;
    wifi_sta_config_t sta;
} wifi_config_t;

// campos principais da estação
typedef struct {
    uint8_t ssid[32];          // nome da rede
    uint8_t password[64];      // senha
    wifi_scan_threshold_t threshold;   // .authmode: segurança mínima aceita
    // ...
} wifi_sta_config_t;
```

---

> Devolve `ESP_OK`, `ESP_ERR_WIFI_NOT_INIT`, `ESP_ERR_INVALID_ARG`, ou `ESP_ERR_WIFI_PASSWORD` com senha inválida

> Grava a configuração na NVS por padrão. Ela continua lá depois de reiniciar

---

```c
wifi_config_t cfg = {
    .sta = {
        .ssid = "minha_rede",
        .password = "minha_senha",
        .threshold.authmode = WIFI_AUTH_WPA2_PSK,
    },
};
ESP_ERROR_CHECK(esp_wifi_set_config(WIFI_IF_STA, &cfg));
```

---

**Nome e senha vindos de variáveis**

O `ssid` e o `password` são arrays de `uint8_t`, então strings que vêm de variáveis precisam ser copiadas:

```c
wifi_config_t cfg = { 0 };
strncpy((char *)cfg.sta.ssid, ssid, sizeof(cfg.sta.ssid));
strncpy((char *)cfg.sta.password, senha, sizeof(cfg.sta.password));
cfg.sta.threshold.authmode = WIFI_AUTH_WPA2_PSK;
```

- Um SSID de 32 caracteres preenche o array inteiro sem `\0`, e o driver aceita assim. Por isso o `strncpy` com o tamanho inteiro é o certo aqui (ver `doc/c/string/strncpy.md`)

> Com `threshold.authmode` em `WIFI_AUTH_WPA2_PSK`, o ESP32 recusa conectar em redes abertas ou com WEP, mesmo que o nome bata. Para uma rede aberta, deixe em `WIFI_AUTH_OPEN`
