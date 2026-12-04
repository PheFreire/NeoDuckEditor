**esp_http_client_cleanup**

> `esp_http_client.h` — componente `esp_http_client`

O `esp_http_client_cleanup` fecha a conexão do cliente, se ainda estiver aberta, e libera toda a memória alocada pelo `esp_http_client_init`, invalidando o handle

```c
#include "esp_http_client.h"

esp_err_t esp_http_client_cleanup(esp_http_client_handle_t client);
```

- `client`: o handle do cliente

---

> Devolve `ESP_OK`, ou `ESP_FAIL`

> Depois dele, o handle não pode ser usado

---

```c
esp_http_client_handle_t cliente = esp_http_client_init(&cfg);

esp_err_t err = esp_http_client_perform(cliente);
// trata o resultado

esp_http_client_cleanup(cliente);   // em todos os caminhos, inclusive no de erro
```

> Esquecer o `esp_http_client_cleanup` em uma função chamada a cada envio vaza alguns KB por chamada, e o firmware fica sem heap depois de algumas horas (ver `../../concepts/memory.md`)
