**esp_http_client_close**

> `esp_http_client.h` — componente `esp_http_client`

O `esp_http_client_close` fecha a conexão aberta pelo `esp_http_client_open`, mantendo o cliente para uma nova requisição ou para ser liberado com `esp_http_client_cleanup`

```c
#include "esp_http_client.h"

esp_err_t esp_http_client_close(esp_http_client_handle_t client);
```

- `client`: o handle do cliente

---

> Devolve `ESP_OK`, ou `ESP_FAIL`

> Depois dele, o mesmo cliente pode fazer um novo `esp_http_client_open`

---

```c
esp_http_client_open(cliente, 0);
esp_http_client_fetch_headers(cliente);
ler_corpo(cliente);
esp_http_client_close(cliente);     // fecha a conexão

esp_http_client_cleanup(cliente);   // libera o cliente
```

> O `esp_http_client_perform` abre e fecha a conexão sozinho. O `esp_http_client_close` só é necessário no caminho com `esp_http_client_open`
