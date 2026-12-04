**Fluxo da conexão**

> `esp_wifi.h` — componente `esp_wifi`

A conexão Wi-Fi no ESP-IDF é assíncrona, o programa faz as chamadas de configuração em uma ordem fixa, liga o rádio e a partir daí reage aos eventos que o driver publica, chamando `esp_wifi_connect` quando a estação inicia e quando a conexão cai, e só usa a rede depois do evento de IP recebido

---

**Ordem das chamadas**

```text
nvs_flash_init                          →  o Wi-Fi guarda calibração e dados na NVS
esp_netif_init                          →  inicia a pilha TCP/IP
esp_event_loop_create_default           →  cria o loop que vai receber os eventos
esp_netif_create_default_wifi_sta       →  cria a interface de rede da estação
esp_wifi_init(&WIFI_INIT_CONFIG_DEFAULT())  →  inicia o driver
esp_event_handler_instance_register     →  registra os handlers de WIFI_EVENT e IP_EVENT
esp_wifi_set_mode(WIFI_MODE_STA)
esp_wifi_set_config(WIFI_IF_STA, &cfg)  →  nome e senha
esp_wifi_start                          →  liga o rádio
```

---

**Sequência de eventos**

```text
esp_wifi_start
    │
WIFI_EVENT_STA_START          →  handler chama esp_wifi_connect
    │
WIFI_EVENT_STA_CONNECTED      →  associado ao roteador, ainda sem IP
    │
IP_EVENT_STA_GOT_IP           →  recebeu IP pelo DHCP, a rede pode ser usada
    │
    ...
    │
WIFI_EVENT_STA_DISCONNECTED   →  caiu ou falhou, handler chama esp_wifi_connect de novo
```

| Evento | Base | Quando | O que fazer |
|--------|------|--------|-------------|
| `WIFI_EVENT_STA_START` | `WIFI_EVENT` | o rádio ligou | `esp_wifi_connect()` |
| `WIFI_EVENT_STA_CONNECTED` | `WIFI_EVENT` | associou ao roteador | esperar o IP |
| `WIFI_EVENT_STA_DISCONNECTED` | `WIFI_EVENT` | caiu ou falhou ao conectar | tentar de novo, com limite |
| `IP_EVENT_STA_GOT_IP` | `IP_EVENT` | recebeu IP | liberar o resto do programa |
| `IP_EVENT_STA_LOST_IP` | `IP_EVENT` | perdeu o IP | parar de usar a rede |

---

**Motivo da desconexão**

O `WIFI_EVENT_STA_DISCONNECTED` traz um `wifi_event_sta_disconnected_t` com o motivo:

```c
if (base == WIFI_EVENT && id == WIFI_EVENT_STA_DISCONNECTED) {
    wifi_event_sta_disconnected_t *d = dados;
    ESP_LOGW(TAG, "desconectado, motivo %d", d->reason);
}
```

| `reason` | Constante | Causa comum |
|----------|-----------|-------------|
| `15` | `WIFI_REASON_4WAY_HANDSHAKE_TIMEOUT` | senha errada |
| `201` | `WIFI_REASON_NO_AP_FOUND` | nome da rede errado, rede fora de alcance ou em 5 GHz |
| `202` | `WIFI_REASON_AUTH_FAIL` | autenticação recusada |
| `8` | `WIFI_REASON_ASSOC_LEAVE` | o próprio programa chamou `esp_wifi_disconnect` |

> Os números dos motivos mudaram entre versões do ESP-IDF. Compare sempre com as constantes `WIFI_REASON_...`, e não com o número
