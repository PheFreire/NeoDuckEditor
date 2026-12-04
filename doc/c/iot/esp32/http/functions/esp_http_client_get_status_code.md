**esp_http_client_get_status_code**

> `esp_http_client.h` — componente `esp_http_client`

O `esp_http_client_get_status_code` devolve o código de status HTTP da última resposta recebida pelo cliente, como `200` para sucesso ou `404` para recurso não encontrado

```c
#include "esp_http_client.h"

int esp_http_client_get_status_code(esp_http_client_handle_t client);
```

- `client`: o handle do cliente

---

> Devolve o código HTTP da resposta

> Só tem valor depois do `esp_http_client_perform` ou do `esp_http_client_fetch_headers`

| Faixa | Significa |
|-------|-----------|
| `200` a `299` | sucesso |
| `300` a `399` | redirecionamento, seguido sozinho pelo cliente |
| `400` a `499` | erro do pedido, como URL errada (`404`) ou sem autorização (`401`) |
| `500` a `599` | erro no servidor |

---

```c
int status = esp_http_client_get_status_code(cliente);
if (status == 401) {
    ESP_LOGE(TAG, "token inválido");
}
```
