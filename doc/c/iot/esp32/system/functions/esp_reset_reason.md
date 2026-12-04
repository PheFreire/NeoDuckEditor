**esp_reset_reason**

> `esp_system.h` — componente `esp_system`

O `esp_reset_reason` diz por que o chip reiniciou da última vez, separando um boot normal de um reinício causado por erro, watchdog, queda de tensão ou deep sleep, o que ajuda a descobrir problemas que acontecem quando ninguém está olhando o monitor

```c
#include "esp_system.h"

esp_reset_reason_t esp_reset_reason(void);
```

---

> Devolve o motivo, um dos valores da tabela

| Valor | Motivo |
|-------|--------|
| `ESP_RST_POWERON` | a placa foi ligada |
| `ESP_RST_EXT` | o pino de reset externo |
| `ESP_RST_SW` | o programa chamou `esp_restart` |
| `ESP_RST_PANIC` | erro fatal, como `abort`, ponteiro inválido ou `ESP_ERROR_CHECK` |
| `ESP_RST_INT_WDT` | watchdog de interrupção, uma ISR demorou demais |
| `ESP_RST_TASK_WDT` | watchdog de task |
| `ESP_RST_WDT` | outros watchdogs |
| `ESP_RST_DEEPSLEEP` | acordou do deep sleep |
| `ESP_RST_BROWNOUT` | a tensão caiu |
| `ESP_RST_UNKNOWN` | não foi possível descobrir |

---

```c
void app_main(void)
{
    esp_reset_reason_t motivo = esp_reset_reason();

    if (motivo == ESP_RST_PANIC || motivo == ESP_RST_TASK_WDT || motivo == ESP_RST_BROWNOUT) {
        ESP_LOGW(TAG, "reiniciou por erro: %d", motivo);
        contar_falha_na_nvs();   // guarda para analisar depois
    }
}
```

> O botão `EN` da DevKit aparece como `ESP_RST_POWERON` em muitas placas, e não como `ESP_RST_EXT`, porque ele corta o chip de forma parecida com desligar
