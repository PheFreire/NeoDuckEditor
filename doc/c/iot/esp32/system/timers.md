**Timers**

> `esp_timer.h` — componente `esp_timer`

O `esp_timer` oferece timers de alta resolução, com precisão de microssegundos, que chamam uma função do programa depois de um tempo ou periodicamente, e também um relógio que conta os microssegundos desde o boot, usado para medir intervalos

```c
#include "esp_timer.h"

static void ao_disparar(void *arg)
{
    ESP_LOGI(TAG, "passou 1 segundo");
}

void app_main(void)
{
    const esp_timer_create_args_t args = {
        .callback = ao_disparar,
        .name = "segundo",
    };
    esp_timer_handle_t timer;

    ESP_ERROR_CHECK(esp_timer_create(&args, &timer));
    ESP_ERROR_CHECK(esp_timer_start_periodic(timer, 1000000));  // 1 000 000 us = 1 s
}
```

---

**Ciclo de vida**

```text
esp_timer_create        →  cria o timer, parado
    │
esp_timer_start_once    →  dispara uma vez depois do tempo
esp_timer_start_periodic →  dispara a cada período, até ser parado
    │
esp_timer_stop          →  para, pode ser iniciado de novo
    │
esp_timer_delete        →  libera, só com o timer parado
```

---

**Onde o callback roda**

- O callback roda em uma task do ESP-IDF chamada `esp_timer`, com prioridade alta, e não em interrupção

- Todos os timers usam a mesma task. Um callback que demora atrasa todos os outros timers

- Pode usar `ESP_LOGx`, mas não deve esperar, como chamar `vTaskDelay` ou esperar um semáforo. Para trabalho longo, o callback avisa uma task por fila ou notificação

---

**esp_timer ou vTaskDelay**

| | `vTaskDelay` | `esp_timer` |
|-|--------------|-------------|
| resolução | 1 tick, 10 ms por padrão | 1 us |
| onde roda | a própria task para e espera | um callback em outra task |
| uso | ritmo de uma task, polling | ações em tempos exatos, timeouts, medir duração |

```c
int64_t inicio = esp_timer_get_time();
processar();
int64_t duracao = esp_timer_get_time() - inicio;
ESP_LOGI(TAG, "processar levou %lld us", duracao);
```

> O FreeRTOS também tem timers de software (`xTimerCreate`), que rodam na task de timers do FreeRTOS com resolução de ticks. No ESP-IDF o `esp_timer` é preferido por ser mais preciso
