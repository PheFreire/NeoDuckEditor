**esp_timer_delete**

> `esp_timer.h` — componente `esp_timer`

O `esp_timer_delete` apaga um timer parado e libera a memória que o `esp_timer_create` alocou, invalidando o handle

```c
#include "esp_timer.h"

esp_err_t esp_timer_delete(esp_timer_handle_t timer);
```

- `timer`: o handle do timer, que precisa estar parado

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_STATE` se o timer ainda estiver rodando

> Depois do `esp_timer_delete`, o handle não pode ser usado em nenhuma outra função

---

```c
esp_timer_stop(timer);      // ignora o erro se já estava parado
esp_timer_delete(timer);
timer = NULL;               // evita usar o handle apagado por engano
```

> Para um timer que existe durante todo o programa, como um timer de amostragem, não há necessidade de apagar. O `esp_timer_delete` serve para timers criados e descartados durante a execução
