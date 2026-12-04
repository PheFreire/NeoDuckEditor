**Sleep**

> `esp_sleep.h` — componente `esp_hw_support`

Os modos de sleep desligam partes do ESP32 para economizar energia, sendo o light sleep uma pausa curta que mantém a memória e continua o programa de onde parou, e o deep sleep um desligamento quase total que só mantém o RTC e faz o chip recomeçar do `app_main` ao acordar

---

| | light sleep | deep sleep |
|-|-------------|------------|
| consumo | cerca de 0.8 mA | cerca de 10 uA |
| RAM | mantida | perdida, exceto a memória RTC |
| ao acordar | continua na linha seguinte | reinicia, roda o `app_main` do início |
| Wi-Fi | desconecta ou precisa de modo especial | desconecta |
| tempo para acordar | menos de 1 ms | cerca de 200 ms, o boot inteiro |

**Fontes para acordar**

| Fonte | Função | Ver |
|-------|--------|-----|
| timer | `esp_sleep_enable_timer_wakeup` | `functions/esp_sleep_enable_timer_wakeup.md` |
| um pino RTC | `esp_sleep_enable_ext0_wakeup` | — |
| vários pinos RTC | `esp_sleep_enable_ext1_wakeup` | — |
| touch | `esp_sleep_enable_touchpad_wakeup` | — |
| GPIO, só no light sleep | `esp_sleep_enable_gpio_wakeup` | — |

---

**Deep sleep periódico**

O padrão de um sensor a bateria: acorda, lê, envia, dorme de novo:

```c
#include "esp_sleep.h"

RTC_DATA_ATTR static int leituras = 0;   // sobrevive ao deep sleep

void app_main(void)
{
    leituras++;
    ESP_LOGI(TAG, "leitura número %d, acordou por %d", leituras, esp_sleep_get_wakeup_cause());

    ler_e_enviar();

    esp_sleep_enable_timer_wakeup(60 * 1000000ULL);  // 60 segundos
    esp_deep_sleep_start();                          // não volta daqui
}
```

- Variáveis normais voltam ao valor inicial a cada despertar, porque a RAM é desligada. Só as marcadas com `RTC_DATA_ATTR` mantêm o valor

- O `RTC_DATA_ATTR` é zerado quando a placa perde energia ou é resetada pelo botão. Para valores que precisam sobreviver a isso, use a NVS (ver `../nvs/nvs.md`)

> Uma placa de desenvolvimento gasta vários miliamperes mesmo com o chip em deep sleep, por causa do conversor USB e do regulador. Os 10 uA só aparecem com o módulo sozinho ou em placas feitas para bateria
