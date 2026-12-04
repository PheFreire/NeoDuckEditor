**esp_http_client_perform**

> `esp_http_client.h` — componente `esp_http_client`

O `esp_http_client_perform` faz a requisição inteira em uma chamada, conectando no servidor, enviando os cabeçalhos e o corpo, recebendo a resposta e entregando o corpo dela ao `event_handler`, e volta só quando tudo terminou

```c
#include "esp_http_client.h"

esp_err_t esp_http_client_perform(esp_http_client_handle_t client);
```

- `client`: o handle do cliente

---

> Devolve `ESP_OK` se a requisição completou, ou um erro como `ESP_ERR_HTTP_CONNECT` ou `ESP_ERR_HTTP_EAGAIN` em caso de timeout

> `ESP_OK` não quer dizer que o servidor respondeu sucesso. Um `404` ou `500` também devolve `ESP_OK`. Confira o `esp_http_client_get_status_code`

> Segue redirecionamentos sozinho

> Bloqueia a task durante toda a requisição

---

```c
esp_err_t err = esp_http_client_perform(cliente);

if (err != ESP_OK) {
    ESP_LOGE(TAG, "sem resposta: %s", esp_err_to_name(err));
} else {
    int status = esp_http_client_get_status_code(cliente);
    if (status >= 200 && status < 300) {
        ESP_LOGI(TAG, "enviado");
    } else {
        ESP_LOGW(TAG, "servidor respondeu %d", status);
    }
}
```

> Sem `event_handler`, o corpo da resposta é descartado. Para ler o corpo sem handler, use o caminho com `esp_http_client_open` e `esp_http_client_read` (ver `../http.md`)
