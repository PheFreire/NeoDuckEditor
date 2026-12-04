**esp_netif_init**

> `esp_netif.h` — componente `esp_netif`

O `esp_netif_init` inicia a pilha TCP/IP do ESP32 e cria a task que processa os pacotes de rede, e precisa ser chamado uma vez antes de criar qualquer interface de rede, seja de Wi-Fi ou de Ethernet

```c
#include "esp_netif.h"

esp_err_t esp_netif_init(void);
```

---

> Devolve `ESP_OK`, ou um erro se a pilha não puder ser iniciada

> Cria a task `tiT`, a task do TCP/IP, com prioridade `18`

> Chamar duas vezes não é permitido. Em programas com vários módulos de rede, faça a chamada em um só lugar, no início

---

```c
ESP_ERROR_CHECK(nvs_flash_init());
ESP_ERROR_CHECK(esp_netif_init());
ESP_ERROR_CHECK(esp_event_loop_create_default());
```

> Depois de iniciada, a pilha não pode ser desligada. Não existe um `esp_netif_deinit` utilizável
