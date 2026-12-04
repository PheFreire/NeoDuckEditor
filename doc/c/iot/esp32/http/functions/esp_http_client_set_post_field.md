**esp_http_client_set_post_field**

> `esp_http_client.h` — componente `esp_http_client`

O `esp_http_client_set_post_field` define o corpo que vai ser enviado na próxima requisição, usado com os métodos POST e PUT junto com o `esp_http_client_perform`

```c
#include "esp_http_client.h"

esp_err_t esp_http_client_set_post_field(esp_http_client_handle_t client, const char *data, int len);
```

- `client`: o handle do cliente

- `data`: ponteiro para o corpo

- `len`: o tamanho do corpo em bytes

---

> Devolve `ESP_OK`, ou `ESP_FAIL`

> **Não copia** o corpo. O `data` precisa continuar existindo e sem mudanças até o `esp_http_client_perform` terminar

> Não muda o método sozinho. Configure `HTTP_METHOD_POST` no `esp_http_client_init` ou com `esp_http_client_set_method`

---

```c
char corpo[128];
int n = snprintf(corpo, sizeof(corpo), "{\"umidade\": %d}", umidade);

esp_http_client_set_method(cliente, HTTP_METHOD_POST);
esp_http_client_set_header(cliente, "Content-Type", "application/json");
esp_http_client_set_post_field(cliente, corpo, n);

esp_http_client_perform(cliente);   // corpo ainda existe aqui
```

> Para corpos grandes, que não cabem na memória de uma vez, use o `esp_http_client_open` com o tamanho total e envie em partes com o `esp_http_client_write`
