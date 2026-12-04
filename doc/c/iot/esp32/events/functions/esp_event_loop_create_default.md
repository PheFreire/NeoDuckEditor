**esp_event_loop_create_default**

> `esp_event.h` — componente `esp_event`

O `esp_event_loop_create_default` cria o loop de eventos padrão do sistema, com uma task própria que entrega os eventos aos handlers, e é usado pelo Wi-Fi, pela rede e por qualquer componente que publica eventos no loop padrão

```c
#include "esp_event.h"

esp_err_t esp_event_loop_create_default(void);
```

---

> Devolve `ESP_OK`, `ESP_ERR_NO_MEM`, ou `ESP_ERR_INVALID_STATE` se o loop padrão já existe

> Precisa ser chamado uma vez, antes de iniciar o Wi-Fi e antes de registrar handlers no loop padrão

---

```c
ESP_ERROR_CHECK(nvs_flash_init());
ESP_ERROR_CHECK(esp_netif_init());
ESP_ERROR_CHECK(esp_event_loop_create_default());
```

> Para eventos do programa que não devem disputar a task com o Wi-Fi, é possível criar loops próprios com `esp_event_loop_create`, usando as funções `esp_event_handler_instance_register_with` e `esp_event_post_to`
