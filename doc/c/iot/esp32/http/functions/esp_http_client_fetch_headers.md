**esp_http_client_fetch_headers**

> `esp_http_client.h` — componente `esp_http_client`

O `esp_http_client_fetch_headers` espera e lê os cabeçalhos da resposta do servidor depois do `esp_http_client_open`, preenchendo o código de status e o tamanho do corpo, e deixa o corpo pronto para ser lido com `esp_http_client_read`

```c
#include "esp_http_client.h"

int64_t esp_http_client_fetch_headers(esp_http_client_handle_t client);
```

- `client`: o handle do cliente

---

> Devolve o tamanho do corpo informado pelo cabeçalho `Content-Length`, `0` se o servidor não informou o tamanho, como em respostas em partes (chunked), ou `-1` em caso de erro

> Depois dele, o `esp_http_client_get_status_code` já tem o código da resposta

---

```c
esp_http_client_open(cliente, 0);

int64_t tamanho = esp_http_client_fetch_headers(cliente);
int status = esp_http_client_get_status_code(cliente);

ESP_LOGI(TAG, "status %d, corpo de %lld bytes", status, tamanho);
```

> Com `0`, o corpo ainda pode existir. Leia com `esp_http_client_read` até ela devolver `0`, sem confiar no tamanho
