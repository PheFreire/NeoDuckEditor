**esp_http_client_set_header**

> `esp_http_client.h` — componente `esp_http_client`

O `esp_http_client_set_header` adiciona ou substitui um cabeçalho que vai ser enviado na próxima requisição do cliente, como o tipo do conteúdo ou um token de autenticação

```c
#include "esp_http_client.h"

esp_err_t esp_http_client_set_header(esp_http_client_handle_t client, const char *key, const char *value);
```

- `client`: o handle do cliente

- `key`: o nome do cabeçalho

- `value`: o valor

---

> Devolve `ESP_OK`, ou `ESP_ERR_NO_MEM`

> O nome e o valor são copiados

---

```c
esp_http_client_set_header(cliente, "Content-Type", "application/json");
esp_http_client_set_header(cliente, "Authorization", "Bearer abc123");
```

> O `esp_http_client_delete_header(cliente, "Authorization")` remove um cabeçalho já adicionado
