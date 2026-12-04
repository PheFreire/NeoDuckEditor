**esp_timer_get_time**

> `esp_timer.h` — componente `esp_timer`

O `esp_timer_get_time` devolve quantos microssegundos se passaram desde que o chip iniciou, sendo a forma mais precisa de medir quanto tempo um trecho de código demora ou quanto tempo passou entre dois eventos

```c
#include "esp_timer.h"

int64_t esp_timer_get_time(void);
```

---

> Devolve o tempo em microssegundos desde o início do `esp_timer`, logo no começo do boot

> O `int64_t` só volta a zero depois de cerca de 292 mil anos, então não precisa se preocupar com estouro

> Pode ser chamado de qualquer task e de ISR

> Volta a zero a cada reset e a cada despertar do deep sleep

---

```c
int64_t inicio = esp_timer_get_time();

ler_sensor();

int64_t gasto = esp_timer_get_time() - inicio;
ESP_LOGI(TAG, "ler_sensor levou %lld us (%.2f ms)", gasto, gasto / 1000.0);
```

---

**Tempo desde o boot em segundos e milissegundos**

```c
int64_t agora_us = esp_timer_get_time();
int64_t agora_ms = agora_us / 1000;
int64_t agora_s = agora_us / 1000000;
```

> Ele não é um relógio de data e hora. Para saber o horário de verdade, o ESP32 precisa buscar a hora em um servidor pela rede com SNTP e depois usar o `time` e o `localtime` da `time.h` (ver `doc/c/time/summary.md`)
