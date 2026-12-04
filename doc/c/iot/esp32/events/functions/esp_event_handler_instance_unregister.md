**esp_event_handler_instance_unregister**

> `esp_event.h` — componente `esp_event`

O `esp_event_handler_instance_unregister` remove um handler registrado no loop de eventos padrão, usando a instância devolvida no registro

```c
#include "esp_event.h"

esp_err_t esp_event_handler_instance_unregister(esp_event_base_t event_base,
                                                int32_t event_id,
                                                esp_event_handler_instance_t instance);
```

- `event_base` e `event_id`: os mesmos usados no registro

- `instance`: a instância devolvida no registro

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` se a combinação não estiver registrada

---

```c
// depois de conectar, o programa não precisa mais saber dos eventos
esp_event_handler_instance_unregister(IP_EVENT, IP_EVENT_STA_GOT_IP, inst_ip);
esp_event_handler_instance_unregister(WIFI_EVENT, ESP_EVENT_ANY_ID, inst_wifi);
```

> A maioria dos handlers do Wi-Fi fica registrada o programa todo, para reconectar quando a rede cair
