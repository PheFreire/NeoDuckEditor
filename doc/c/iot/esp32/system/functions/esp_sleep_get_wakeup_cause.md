**esp_sleep_get_wakeup_cause**

> `esp_sleep.h` — componente `esp_hw_support`

O `esp_sleep_get_wakeup_cause` diz qual fonte acordou o chip do último sleep, permitindo que o `app_main` saiba se está rodando por causa de um despertar ou de um boot normal

```c
#include "esp_sleep.h"

esp_sleep_wakeup_cause_t esp_sleep_get_wakeup_cause(void);
```

---

> Devolve a causa, um dos valores da tabela

> Depois de ligar a placa ou de um reset, devolve `ESP_SLEEP_WAKEUP_UNDEFINED`

| Valor | Acordou por |
|-------|-------------|
| `ESP_SLEEP_WAKEUP_UNDEFINED` | não veio de um sleep |
| `ESP_SLEEP_WAKEUP_TIMER` | timer do RTC |
| `ESP_SLEEP_WAKEUP_EXT0` | um pino RTC |
| `ESP_SLEEP_WAKEUP_EXT1` | um conjunto de pinos RTC |
| `ESP_SLEEP_WAKEUP_TOUCHPAD` | touch |
| `ESP_SLEEP_WAKEUP_GPIO` | GPIO, no light sleep |
| `ESP_SLEEP_WAKEUP_UART` | dados na UART, no light sleep |

---

```c
void app_main(void)
{
    switch (esp_sleep_get_wakeup_cause()) {
    case ESP_SLEEP_WAKEUP_TIMER:
        ESP_LOGI(TAG, "hora de medir");
        medir_e_enviar();
        break;
    case ESP_SLEEP_WAKEUP_EXT0:
        ESP_LOGI(TAG, "botão apertado");
        mostrar_status();
        break;
    default:
        ESP_LOGI(TAG, "primeiro boot");
        configurar();
        break;
    }

    esp_sleep_enable_timer_wakeup(60 * 1000000ULL);
    esp_sleep_enable_ext0_wakeup(GPIO_NUM_33, 0);
    esp_deep_sleep_start();
}
```
