**esp_deep_sleep_start**

> `esp_sleep.h` — componente `esp_hw_support`

O `esp_deep_sleep_start` coloca o ESP32 em deep sleep, desligando as CPUs, a RAM e quase todos os periféricos, e só volta quando uma das fontes configuradas acorda o chip, que então reinicia e roda o `app_main` do início

```c
#include "esp_sleep.h"

void esp_deep_sleep_start(void);
```

---

> Não devolve. Nenhuma linha depois dele é executada

> Ao acordar, o chip passa pelo boot inteiro, com `rst:0x5 (DEEPSLEEP_RESET)` no monitor

> Sem nenhuma fonte de despertar configurada, o chip dorme até ser resetado ou perder energia

> Só as variáveis marcadas com `RTC_DATA_ATTR` mantêm o valor (ver `../sleep.md`)

---

```c
RTC_DATA_ATTR static int ciclos = 0;

void app_main(void)
{
    ciclos++;
    ESP_LOGI(TAG, "ciclo %d", ciclos);

    esp_sleep_enable_timer_wakeup(5 * 1000000ULL);
    ESP_LOGI(TAG, "dormindo por 5 s");
    esp_deep_sleep_start();
}
```

```text
I (300) app: ciclo 1
I (300) app: dormindo por 5 s
...
rst:0x5 (DEEPSLEEP_RESET),boot:0x13 (SPI_FAST_FLASH_BOOT)
...
I (300) app: ciclo 2
```

> Antes do deep sleep, desligue o Wi-Fi com `esp_wifi_stop` e termine o que estiver pendente, como gravações na NVS. Tudo que estava na RAM se perde
