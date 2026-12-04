**xEventGroupCreate**

> `freertos/event_groups.h` — componente `freertos`

O `xEventGroupCreate` cria um event group, um conjunto de bits de sinalização que começam todos desligados, e devolve o handle usado para ligar, desligar e esperar esses bits

```c
#include "freertos/FreeRTOS.h"
#include "freertos/event_groups.h"

EventGroupHandle_t xEventGroupCreate(void);
```

---

> Devolve o handle, ou `NULL` se faltou memória

> Todos os bits começam em `0`

> No ESP-IDF cada grupo tem 24 bits utilizáveis

---

```c
#define WIFI_CONECTADO BIT0
#define WIFI_FALHOU    BIT1

static EventGroupHandle_t eventos_wifi;

void app_main(void)
{
    eventos_wifi = xEventGroupCreate();
    // ...
}
```

> Defina os bits como macros com nomes claros. `xEventGroupWaitBits(grupo, BIT0 | BIT1, ...)` em vários lugares do código fica impossível de entender depois
