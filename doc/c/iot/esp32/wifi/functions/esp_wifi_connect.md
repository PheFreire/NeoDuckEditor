**esp_wifi_connect**

> `esp_wifi.h` — componente `esp_wifi`

O `esp_wifi_connect` começa a conexão da estação com a rede configurada, procurando o roteador, autenticando com a senha e associando, e o resultado chega depois pelos eventos `WIFI_EVENT_STA_CONNECTED` ou `WIFI_EVENT_STA_DISCONNECTED`

```c
#include "esp_wifi.h"

esp_err_t esp_wifi_connect(void);
```

---

> Devolve `ESP_OK` quando a tentativa começou, ou `ESP_ERR_WIFI_NOT_INIT`, `ESP_ERR_WIFI_NOT_STARTED`, `ESP_ERR_WIFI_CONN` e `ESP_ERR_WIFI_SSID` em erros de estado e configuração

> O `ESP_OK` não quer dizer que conectou. A função volta logo, e a conexão acontece em segundo plano

---

```c
static void ao_evento(void *arg, esp_event_base_t base, int32_t id, void *dados)
{
    if (base == WIFI_EVENT && (id == WIFI_EVENT_STA_START || id == WIFI_EVENT_STA_DISCONNECTED)) {
        esp_wifi_connect();   // conecta ao iniciar e reconecta ao cair
    }
}
```

---

**Reconexão com intervalo**

Chamar o `esp_wifi_connect` direto no handler de desconexão tenta de novo na hora, sem parar. Quando o roteador está desligado, isso ocupa o rádio sem fim. Um intervalo crescente é mais gentil:

```c
static int espera_ms = 1000;

static void tarefa_reconectar(void *arg)
{
    vTaskDelay(pdMS_TO_TICKS(espera_ms));
    espera_ms = (espera_ms < 60000) ? espera_ms * 2 : 60000;   // até 1 minuto
    esp_wifi_connect();
    vTaskDelete(NULL);
}

// no handler
if (id == WIFI_EVENT_STA_DISCONNECTED) {
    xTaskCreate(tarefa_reconectar, "reconectar", 2048, NULL, 3, NULL);
}

// ao receber o IP
espera_ms = 1000;
```

> Não espere dentro do handler. Um `vTaskDelay` no handler trava a task do loop de eventos e atrasa todos os outros eventos
