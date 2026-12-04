**esp_timer_start_periodic**

> `esp_timer.h` — componente `esp_timer`

O `esp_timer_start_periodic` inicia um timer para disparar repetidamente, chamando o callback a cada período em microssegundos até ser parado com `esp_timer_stop`

```c
#include "esp_timer.h"

esp_err_t esp_timer_start_periodic(esp_timer_handle_t timer, uint64_t period);
```

- `timer`: o handle criado pelo `esp_timer_create`

- `period`: o intervalo entre disparos, em microssegundos

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_STATE` se o timer já estiver rodando

> O primeiro disparo acontece depois de um período, e não logo ao iniciar

> O período é mantido sem acumular atraso. Se um disparo atrasar, o próximo continua marcado em relação ao início

---

```c
static void amostrar(void *arg)
{
    int valor;
    adc_oneshot_read(adc, ADC_CHANNEL_6, &valor);
    xQueueSend(fila_amostras, &valor, 0);   // não espera, o callback não pode travar
}

const esp_timer_create_args_t args = {
    .callback = amostrar,
    .name = "amostragem",
};
esp_timer_handle_t timer;
ESP_ERROR_CHECK(esp_timer_create(&args, &timer));
ESP_ERROR_CHECK(esp_timer_start_periodic(timer, 10000));  // 100 amostras por segundo
```

> Períodos muito curtos, abaixo de 50 us, ocupam a task do `esp_timer` o tempo todo. Para frequências altas use um periférico, como o LEDC para PWM ou o modo contínuo do ADC
