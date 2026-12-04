**esp_event_post**

> `esp_event.h` — componente `esp_event`

O `esp_event_post` publica um evento no loop de eventos padrão, copiando os dados do evento para uma fila interna, e os handlers registrados são chamados depois, na task do loop

```c
#include "esp_event.h"

esp_err_t esp_event_post(esp_event_base_t event_base,
                         int32_t event_id,
                         const void *event_data,
                         size_t event_data_size,
                         TickType_t ticks_to_wait);
```

- `event_base`: a base do evento

- `event_id`: o id do evento

- `event_data`: ponteiro para os dados, ou `NULL`

- `event_data_size`: o tamanho dos dados em bytes

- `ticks_to_wait`: quanto esperar se a fila do loop estiver cheia

---

> Devolve `ESP_OK`, `ESP_ERR_TIMEOUT` se a fila ficou cheia até o tempo acabar, ou `ESP_ERR_INVALID_ARG`

> Os dados são copiados. A variável original pode ser alterada logo depois

> Volta antes dos handlers rodarem

---

```c
typedef struct {
    int canal;
    int valor_mv;
} LeituraEvento;

LeituraEvento ev = { .canal = 6, .valor_mv = 1830 };
esp_event_post(SENSOR_EVENT, SENSOR_EVENT_LEITURA, &ev, sizeof(ev), pdMS_TO_TICKS(10));
```

> Em ISR use o `esp_event_isr_post`, que nunca espera e só aceita dados pequenos. A base precisa ter sido declarada com `ESP_EVENT_DECLARE_BASE` e definida com `ESP_EVENT_DEFINE_BASE` (ver `../events.md`)
