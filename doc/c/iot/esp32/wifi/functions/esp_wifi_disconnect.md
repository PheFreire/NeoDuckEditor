**esp_wifi_disconnect**

> `esp_wifi.h` — componente `esp_wifi`

O `esp_wifi_disconnect` desconecta a estação do roteador, mantendo o rádio ligado, e gera o evento `WIFI_EVENT_STA_DISCONNECTED` com o motivo `WIFI_REASON_ASSOC_LEAVE`

```c
#include "esp_wifi.h"

esp_err_t esp_wifi_disconnect(void);
```

---

> Devolve `ESP_OK`, `ESP_ERR_WIFI_NOT_INIT` ou `ESP_ERR_WIFI_NOT_STARTED`

> O handler de desconexão também recebe esse evento. Um handler que sempre reconecta vai reconectar logo em seguida

---

```c
static volatile bool desconexao_pedida = false;

void trocar_de_rede(const char *ssid, const char *senha)
{
    desconexao_pedida = true;
    esp_wifi_disconnect();
    configurar_rede(ssid, senha);   // esp_wifi_set_config com os dados novos
    esp_wifi_connect();
}

// no handler, que roda depois, na task do loop de eventos
if (id == WIFI_EVENT_STA_CONNECTED) {
    desconexao_pedida = false;      // a troca terminou, volta a reconectar sozinho
} else if (id == WIFI_EVENT_STA_DISCONNECTED && !desconexao_pedida) {
    esp_wifi_connect();
}
```

> Para trocar de rede, não é preciso parar o Wi-Fi. Desconectar, mudar a configuração e conectar de novo é suficiente
