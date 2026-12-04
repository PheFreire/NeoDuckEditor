**esp_http_client_init**

> `esp_http_client.h` — componente `esp_http_client`

O `esp_http_client_init` cria um cliente HTTP a partir de uma configuração com a URL, o método, o tempo limite e as opções de segurança, alocando os buffers, mas sem abrir nenhuma conexão ainda

```c
#include "esp_http_client.h"

esp_http_client_handle_t esp_http_client_init(const esp_http_client_config_t *config);
```

- `config`: ponteiro para a configuração

| Campo | O que define | Padrão |
|-------|--------------|--------|
| `url` | o endereço completo, com `http://` ou `https://` | obrigatório |
| `method` | `HTTP_METHOD_GET`, `HTTP_METHOD_POST`, `HTTP_METHOD_PUT`, `HTTP_METHOD_DELETE` | `GET` |
| `timeout_ms` | tempo limite de cada operação de rede | `5000` |
| `event_handler` | função chamada a cada evento | `NULL` |
| `user_data` | ponteiro entregue no `evt->user_data` | `NULL` |
| `crt_bundle_attach` | verificação de certificado para HTTPS | `NULL` |
| `buffer_size` | tamanho do buffer de recebimento | `512` |

---

> Devolve o handle do cliente, ou `NULL` se a configuração for inválida ou faltar memória

> A URL é copiada. A string original pode deixar de existir depois

> Todo cliente criado precisa de um `esp_http_client_cleanup` (ver `esp_http_client_cleanup.md`)

---

```c
esp_http_client_config_t cfg = {
    .url = "http://192.168.0.10:8080/status",
    .timeout_ms = 3000,
};
esp_http_client_handle_t cliente = esp_http_client_init(&cfg);
if (cliente == NULL) {
    ESP_LOGE(TAG, "falha ao criar o cliente");
    return;
}
```

> O mesmo cliente pode fazer várias requisições seguidas para o mesmo servidor, reaproveitando a conexão. Para mudar o caminho, use o `esp_http_client_set_url` entre uma e outra
