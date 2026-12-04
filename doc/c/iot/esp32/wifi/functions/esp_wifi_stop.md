**esp_wifi_stop**

> `esp_wifi.h` — componente `esp_wifi`

O `esp_wifi_stop` desliga o rádio, desconectando a estação ou derrubando a rede do ponto de acesso, e libera a energia gasta pelo Wi-Fi, mantendo o driver iniciado para um `esp_wifi_start` posterior

```c
#include "esp_wifi.h"

esp_err_t esp_wifi_stop(void);
```

---

> Devolve `ESP_OK`, ou `ESP_ERR_WIFI_NOT_INIT`

> Gera o `WIFI_EVENT_STA_STOP`, e antes dele o `WIFI_EVENT_STA_DISCONNECTED` se estava conectado

---

```c
enviar_leitura();

esp_wifi_stop();                              // desliga o rádio antes de dormir
esp_sleep_enable_timer_wakeup(300 * 1000000ULL);
esp_deep_sleep_start();
```

> Para liberar também a memória do driver, chame o `esp_wifi_deinit` depois do `esp_wifi_stop`. Para usar o Wi-Fi de novo, será preciso começar do `esp_wifi_init`
