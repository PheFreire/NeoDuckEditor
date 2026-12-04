**esp_light_sleep_start**

> `esp_sleep.h` — componente `esp_hw_support`

O `esp_light_sleep_start` coloca o ESP32 em light sleep, pausando as CPUs e o clock dos periféricos mas mantendo a RAM, e quando uma fonte configurada acorda o chip, o programa continua na linha seguinte como se nada tivesse acontecido

```c
#include "esp_sleep.h"

esp_err_t esp_light_sleep_start(void);
```

---

> Devolve `ESP_OK` depois de acordar, ou `ESP_ERR_SLEEP_REJECT` se uma fonte de despertar já estava ativa antes de dormir

> As variáveis, as tasks e o estado do programa são mantidos

> Todas as tasks param junto, não só a que chamou

---

```c
gpio_wakeup_enable(GPIO_NUM_0, GPIO_INTR_LOW_LEVEL);   // botão BOOT apertado
esp_sleep_enable_gpio_wakeup();
esp_sleep_enable_timer_wakeup(30 * 1000000ULL);

while (1) {
    ESP_LOGI(TAG, "dormindo");
    uart_wait_tx_idle_polling(CONFIG_ESP_CONSOLE_UART_NUM);  // espera o log sair antes de dormir

    esp_light_sleep_start();

    ESP_LOGI(TAG, "acordou por %d", esp_sleep_get_wakeup_cause());
}
```

> Sem esperar a UART esvaziar, a última mensagem de log sai cortada, porque o clock da UART para no meio da transmissão
