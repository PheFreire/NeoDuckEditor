**xTaskGetTickCount**

> `freertos/task.h` — componente `freertos`

O `xTaskGetTickCount` devolve quantos ticks se passaram desde que o escalonador do FreeRTOS começou, usado para medir intervalos na mesma unidade das esperas e para iniciar o `xTaskDelayUntil`

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"

TickType_t xTaskGetTickCount(void);
```

---

> Devolve a contagem de ticks. Com o tick padrão, cada unidade é 10 ms

> O `TickType_t` tem 32 bits e volta a zero depois de cerca de 497 dias com tick de 10 ms. A subtração `agora - antes` continua certa nessa virada, por ser sem sinal

> Dentro de ISR use o `xTaskGetTickCountFromISR`

---

```c
TickType_t inicio = xTaskGetTickCount();

esperar_conexao();

TickType_t gasto = xTaskGetTickCount() - inicio;
ESP_LOGI(TAG, "conectou em %lu ms", gasto * portTICK_PERIOD_MS);
```

---

**Timeout sem bloquear**

```c
TickType_t limite = xTaskGetTickCount() + pdMS_TO_TICKS(5000);

while (!sensor_pronto()) {
    if ((int32_t)(xTaskGetTickCount() - limite) >= 0) {
        ESP_LOGE(TAG, "sensor não respondeu em 5 s");
        break;
    }
    vTaskDelay(pdMS_TO_TICKS(50));
}
```

> Para medir tempos menores que um tick, use o `esp_timer_get_time`, que conta em microssegundos (ver `../../system/functions/esp_timer_get_time.md`)
