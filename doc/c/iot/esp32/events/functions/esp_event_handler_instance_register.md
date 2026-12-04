**esp_event_handler_instance_register**

> `esp_event.h` — componente `esp_event`

O `esp_event_handler_instance_register` registra uma função handler no loop de eventos padrão para ser chamada quando um evento de uma base e id escolhidos for publicado, devolvendo uma instância que identifica esse registro

```c
#include "esp_event.h"

esp_err_t esp_event_handler_instance_register(esp_event_base_t event_base,
                                              int32_t event_id,
                                              esp_event_handler_t event_handler,
                                              void *event_handler_arg,
                                              esp_event_handler_instance_t *instance);
```

- `event_base`: a base, como `WIFI_EVENT`, ou `ESP_EVENT_ANY_BASE` para todas

- `event_id`: o id, ou `ESP_EVENT_ANY_ID` para todos da base

- `event_handler`: a função, no formato `void f(void *arg, esp_event_base_t base, int32_t id, void *dados)`

- `event_handler_arg`: ponteiro entregue no `arg` do handler

- `instance`: onde gravar a instância do registro, usada para remover. `NULL` se nunca for remover

---

> Devolve `ESP_OK`, `ESP_ERR_NO_MEM`, ou `ESP_ERR_INVALID_ARG`

> O mesmo handler pode ser registrado várias vezes para eventos diferentes

---

```c
esp_event_handler_instance_t inst_wifi;
esp_event_handler_instance_t inst_ip;

ESP_ERROR_CHECK(esp_event_handler_instance_register(WIFI_EVENT, ESP_EVENT_ANY_ID,
                                                    ao_evento, NULL, &inst_wifi));
ESP_ERROR_CHECK(esp_event_handler_instance_register(IP_EVENT, IP_EVENT_STA_GOT_IP,
                                                    ao_evento, NULL, &inst_ip));
```

> Registre os handlers antes de chamar a função que gera os eventos. Um handler do `WIFI_EVENT_STA_START` registrado depois do `esp_wifi_start` pode perder o evento
