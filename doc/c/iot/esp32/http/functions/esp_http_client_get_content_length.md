**esp_http_client_get_content_length**

> `esp_http_client.h` — componente `esp_http_client`

O `esp_http_client_get_content_length` devolve o tamanho do corpo da resposta informado pelo servidor no cabeçalho `Content-Length`, usado para alocar o buffer certo ou mostrar o progresso de um download

```c
#include "esp_http_client.h"

int64_t esp_http_client_get_content_length(esp_http_client_handle_t client);
```

- `client`: o handle do cliente

---

> Devolve o tamanho em bytes, ou `-1` se o servidor não informou, como em respostas em partes (chunked)

> Só tem valor depois do `esp_http_client_perform` ou do `esp_http_client_fetch_headers`

---

```c
int64_t tamanho = esp_http_client_get_content_length(cliente);

if (tamanho > 0 && tamanho < 4096) {
    char *corpo = malloc(tamanho + 1);
    // ler com esp_http_client_read até completar tamanho bytes
    free(corpo);
} else if (tamanho < 0) {
    ESP_LOGW(TAG, "tamanho desconhecido, lendo em pedaços");
}
```

> Não aloque um buffer com o tamanho informado sem limitar. Um servidor que responde com um `Content-Length` enorme faria o `malloc` tentar pegar mais memória do que o ESP32 tem
