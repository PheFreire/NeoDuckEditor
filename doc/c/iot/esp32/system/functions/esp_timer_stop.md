**esp_timer_stop**

> `esp_timer.h` — componente `esp_timer`

O `esp_timer_stop` para um timer que está rodando, cancelando o próximo disparo de um timer único ou todos os disparos seguintes de um periódico, sem apagar o timer

```c
#include "esp_timer.h"

esp_err_t esp_timer_stop(esp_timer_handle_t timer);
```

- `timer`: o handle do timer

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_STATE` se o timer não estiver rodando

> Se o callback estiver rodando naquele momento, ele termina normalmente. O `esp_timer_stop` só impede os próximos

> Depois de parado, o timer pode ser iniciado de novo com `esp_timer_start_once` ou `esp_timer_start_periodic`

---

```c
esp_timer_start_periodic(timer_pisca, 250000);   // pisca a cada 250 ms

// ...

esp_timer_stop(timer_pisca);                     // para de piscar
gpio_set_level(GPIO_NUM_2, 0);
```

> Parar um timer que já disparou e está parado devolve `ESP_ERR_INVALID_STATE`. Não use `ESP_ERROR_CHECK` em um `esp_timer_stop` que pode encontrar o timer parado
