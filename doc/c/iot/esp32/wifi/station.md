**Modo estação**

> `esp_wifi.h` — componente `esp_wifi`

No modo estação o ESP32 se conecta a um roteador como qualquer outro dispositivo da rede, recebe um IP pelo DHCP e passa a poder abrir conexões com a rede local e com a internet, e o padrão do ESP-IDF é encapsular toda a conexão em uma função que só volta depois de conectar ou desistir

---

```c
#include <string.h>
#include "freertos/FreeRTOS.h"
#include "freertos/event_groups.h"
#include "esp_wifi.h"
#include "esp_event.h"
#include "esp_netif.h"
#include "esp_log.h"
#include "nvs_flash.h"

#define WIFI_SSID      "minha_rede"
#define WIFI_SENHA     "minha_senha"
#define MAX_TENTATIVAS 5

#define BIT_CONECTADO  BIT0
#define BIT_FALHOU     BIT1

static const char *TAG = "wifi";
static EventGroupHandle_t eventos_wifi;
static int tentativas = 0;

static void ao_evento(void *arg, esp_event_base_t base, int32_t id, void *dados)
{
    if (base == WIFI_EVENT && id == WIFI_EVENT_STA_START) {
        esp_wifi_connect();

    } else if (base == WIFI_EVENT && id == WIFI_EVENT_STA_DISCONNECTED) {
        xEventGroupClearBits(eventos_wifi, BIT_CONECTADO);
        if (tentativas < MAX_TENTATIVAS) {
            tentativas++;
            ESP_LOGW(TAG, "tentando de novo (%d de %d)", tentativas, MAX_TENTATIVAS);
            esp_wifi_connect();
        } else {
            xEventGroupSetBits(eventos_wifi, BIT_FALHOU);
        }

    } else if (base == IP_EVENT && id == IP_EVENT_STA_GOT_IP) {
        ip_event_got_ip_t *ev = dados;
        ESP_LOGI(TAG, "IP: " IPSTR, IP2STR(&ev->ip_info.ip));
        tentativas = 0;
        xEventGroupSetBits(eventos_wifi, BIT_CONECTADO);
    }
}

static esp_err_t wifi_conectar(void)
{
    eventos_wifi = xEventGroupCreate();

    ESP_ERROR_CHECK(esp_netif_init());
    ESP_ERROR_CHECK(esp_event_loop_create_default());
    esp_netif_create_default_wifi_sta();

    wifi_init_config_t cfg_init = WIFI_INIT_CONFIG_DEFAULT();
    ESP_ERROR_CHECK(esp_wifi_init(&cfg_init));

    ESP_ERROR_CHECK(esp_event_handler_instance_register(WIFI_EVENT, ESP_EVENT_ANY_ID, ao_evento, NULL, NULL));
    ESP_ERROR_CHECK(esp_event_handler_instance_register(IP_EVENT, IP_EVENT_STA_GOT_IP, ao_evento, NULL, NULL));

    wifi_config_t cfg = {
        .sta = {
            .ssid = WIFI_SSID,
            .password = WIFI_SENHA,
            .threshold.authmode = WIFI_AUTH_WPA2_PSK,   // recusa redes menos seguras
        },
    };
    ESP_ERROR_CHECK(esp_wifi_set_mode(WIFI_MODE_STA));
    ESP_ERROR_CHECK(esp_wifi_set_config(WIFI_IF_STA, &cfg));
    ESP_ERROR_CHECK(esp_wifi_start());

    EventBits_t bits = xEventGroupWaitBits(eventos_wifi, BIT_CONECTADO | BIT_FALHOU,
                                           pdFALSE, pdFALSE, portMAX_DELAY);

    return (bits & BIT_CONECTADO) ? ESP_OK : ESP_FAIL;
}

void app_main(void)
{
    esp_err_t err = nvs_flash_init();
    if (err == ESP_ERR_NVS_NO_FREE_PAGES || err == ESP_ERR_NVS_NEW_VERSION_FOUND) {
        ESP_ERROR_CHECK(nvs_flash_erase());
        err = nvs_flash_init();
    }
    ESP_ERROR_CHECK(err);

    if (wifi_conectar() == ESP_OK) {
        ESP_LOGI(TAG, "conectado, a rede pode ser usada");
    } else {
        ESP_LOGE(TAG, "não foi possível conectar em %s", WIFI_SSID);
    }
}
```

```text
I (620) wifi:wifi driver task: 3ffc0e40, prio:23, stack:6656, core=0
I (850) wifi:new:<6,0>, old:<1,0>, ap:<255,255>, sta:<6,0>, prov:<0,0>
I (1650) wifi:connected with minha_rede, aid = 3, channel 6, BW20, bssid = aa:bb:cc:dd:ee:ff
I (2720) esp_netif_handlers: sta ip: 192.168.0.42, mask: 255.255.255.0, gw: 192.168.0.1
I (2720) wifi: IP: 192.168.0.42
I (2720) wifi: conectado, a rede pode ser usada
```

---

**Depois de conectar**

- O contador de tentativas volta a zero a cada conexão, então uma queda depois de horas conectado também ganha 5 tentativas

- Depois do `BIT_FALHOU` o programa não tenta mais. Um firmware que precisa ficar conectado pode, em vez de desistir, esperar alguns segundos e chamar `esp_wifi_connect` de novo em uma task

- Tasks que usam a rede esperam o `BIT_CONECTADO` antes de cada envio, com `xEventGroupWaitBits` (ver `../freertos/event-groups.md`)

> Nome e senha da rede escritos no código vão para o repositório junto com o código. Coloque em um `Kconfig.projbuild` fora do git ou na NVS, gravados por uma tela de configuração (ver `../tooling/commands/menuconfig.md`)
