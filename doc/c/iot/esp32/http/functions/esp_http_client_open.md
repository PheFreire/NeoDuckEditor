**esp_http_client_open**

> `esp_http_client.h` — componente `esp_http_client`

O `esp_http_client_open` conecta no servidor e envia a linha da requisição e os cabeçalhos, deixando a conexão aberta para o programa enviar o corpo com `esp_http_client_write` e ler a resposta com `esp_http_client_read`

```c
#include "esp_http_client.h"

esp_err_t esp_http_client_open(esp_http_client_handle_t client, int write_len);
```

- `client`: o handle do cliente

- `write_len`: quantos bytes de corpo vão ser enviados depois. `0` para requisições sem corpo, como GET

---

> Devolve `ESP_OK`, ou um erro de conexão

> Depois dele, o próximo passo é o `esp_http_client_write`, se `write_len` for maior que `0`, ou o `esp_http_client_fetch_headers`

---

```c
// POST em partes
esp_http_client_set_method(cliente, HTTP_METHOD_POST);
esp_http_client_open(cliente, tamanho_total);

esp_http_client_write(cliente, parte1, tam1);
esp_http_client_write(cliente, parte2, tam2);

esp_http_client_fetch_headers(cliente);
int status = esp_http_client_get_status_code(cliente);
esp_http_client_close(cliente);
```

> Todo `esp_http_client_open` com sucesso precisa de um `esp_http_client_close` (ver `esp_http_client_close.md`)
