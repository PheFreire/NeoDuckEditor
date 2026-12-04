**esp_timer_start_once**

> `esp_timer.h` — componente `esp_timer`

O `esp_timer_start_once` inicia um timer para disparar uma única vez depois de um tempo em microssegundos, chamando o callback e voltando a ficar parado

```c
#include "esp_timer.h"

esp_err_t esp_timer_start_once(esp_timer_handle_t timer, uint64_t timeout_us);
```

- `timer`: o handle criado pelo `esp_timer_create`

- `timeout_us`: quanto tempo esperar, em microssegundos

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_STATE` se o timer já estiver rodando

> Depois do disparo, o timer pode ser iniciado de novo com outro `esp_timer_start_once`

---

```c
// timeout: se nenhuma resposta chegar em 2 segundos, o callback avisa
esp_timer_start_once(timer_timeout, 2 * 1000000);

// a resposta chegou antes, cancela o timeout
esp_timer_stop(timer_timeout);
```

---

**Reiniciando a contagem**

Para empurrar o disparo para frente, como em um botão que desliga uma luz depois de 30 segundos sem uso, pare e inicie de novo:

```c
static void ao_mexer(void)
{
    esp_timer_stop(timer_luz);                    // ESP_ERR_INVALID_STATE se já estava parado, sem problema
    esp_timer_start_once(timer_luz, 30 * 1000000ULL);
}
```

> O `esp_timer_restart` faz o mesmo em uma chamada, mas só funciona com o timer rodando
