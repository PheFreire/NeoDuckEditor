**http**

> `esp_http_client.h` — componente `esp_http_client`

O `esp_http_client` é o cliente HTTP do ESP-IDF, que faz requisições GET, POST e dos outros métodos para servidores na rede local ou na internet, com suporte a HTTPS, cabeçalhos, redirecionamentos e leitura da resposta em partes, e só pode ser usado depois que o Wi-Fi recebeu um IP

```c
#include "esp_http_client.h"

static void enviar_leitura(float temp)
{
    char corpo[64];
    int n = snprintf(corpo, sizeof(corpo), "{\"temperatura\": %.1f}", temp);

    esp_http_client_config_t cfg = {
        .url = "http://192.168.0.10:8080/leituras",
        .method = HTTP_METHOD_POST,
        .timeout_ms = 5000,
    };
    esp_http_client_handle_t cliente = esp_http_client_init(&cfg);

    esp_http_client_set_header(cliente, "Content-Type", "application/json");
    esp_http_client_set_post_field(cliente, corpo, n);

    esp_err_t err = esp_http_client_perform(cliente);
    if (err == ESP_OK) {
        ESP_LOGI(TAG, "status %d", esp_http_client_get_status_code(cliente));
    } else {
        ESP_LOGE(TAG, "falhou: %s", esp_err_to_name(err));
    }

    esp_http_client_cleanup(cliente);
}
```

---

**Duas formas de usar**

```text
perform (simples)                          open e read (controle total)
esp_http_client_init                       esp_http_client_init
esp_http_client_set_header ...             esp_http_client_open
esp_http_client_perform  →  tudo           esp_http_client_fetch_headers
    corpo chega no event_handler           esp_http_client_read  (em loop)
esp_http_client_get_status_code            esp_http_client_close
esp_http_client_cleanup                    esp_http_client_cleanup
```

- Com o `perform`, a requisição inteira acontece em uma chamada. O corpo da resposta só pode ser lido em um `event_handler`

- Com o `open` e o `read`, o programa lê o corpo em pedaços para um buffer próprio, sem handler. É o mais simples para ler respostas

---

**Lendo a resposta com open e read**

```c
static int http_get(const char *url, char *resposta, int tamanho)
{
    esp_http_client_config_t cfg = { .url = url, .timeout_ms = 5000 };
    esp_http_client_handle_t cliente = esp_http_client_init(&cfg);

    if (esp_http_client_open(cliente, 0) != ESP_OK) {   // 0 bytes de corpo para enviar
        esp_http_client_cleanup(cliente);
        return -1;
    }

    esp_http_client_fetch_headers(cliente);

    int total = 0;
    int lidos;
    while ((lidos = esp_http_client_read(cliente, resposta + total, tamanho - 1 - total)) > 0) {
        total += lidos;
    }
    resposta[total] = '\0';

    int status = esp_http_client_get_status_code(cliente);

    esp_http_client_close(cliente);
    esp_http_client_cleanup(cliente);
    return status;
}

char corpo[512];
int status = http_get("http://192.168.0.10:8080/config", corpo, sizeof(corpo));
ESP_LOGI(TAG, "status %d: %s", status, corpo);
```

---

**Lendo a resposta com event_handler**

```c
typedef struct {
    char buffer[512];
    int usado;
} Resposta;

static esp_err_t ao_evento_http(esp_http_client_event_t *evt)
{
    Resposta *r = evt->user_data;

    if (evt->event_id == HTTP_EVENT_ON_DATA) {
        int cabe = sizeof(r->buffer) - 1 - r->usado;
        int copiar = evt->data_len < cabe ? evt->data_len : cabe;
        memcpy(r->buffer + r->usado, evt->data, copiar);
        r->usado += copiar;
        r->buffer[r->usado] = '\0';
    }
    return ESP_OK;
}

Resposta resp = { 0 };
esp_http_client_config_t cfg = {
    .url = "http://192.168.0.10:8080/config",
    .event_handler = ao_evento_http,
    .user_data = &resp,
};
```

| Evento | Quando |
|--------|--------|
| `HTTP_EVENT_ON_CONNECTED` | conectou no servidor |
| `HTTP_EVENT_ON_HEADER` | recebeu um cabeçalho, em `evt->header_key` e `evt->header_value` |
| `HTTP_EVENT_ON_DATA` | recebeu um pedaço do corpo, em `evt->data` e `evt->data_len` |
| `HTTP_EVENT_ON_FINISH` | a resposta terminou |
| `HTTP_EVENT_ERROR` | erro na conexão |
| `HTTP_EVENT_DISCONNECTED` | a conexão fechou |

---

**HTTPS**

Para HTTPS, o cliente precisa verificar o certificado do servidor. O pacote de certificados do ESP-IDF já tem os das autoridades mais usadas:

```c
#include "esp_crt_bundle.h"

esp_http_client_config_t cfg = {
    .url = "https://api.exemplo.com/dados",
    .crt_bundle_attach = esp_crt_bundle_attach,
};
```

- Sem o `crt_bundle_attach`, uma URL `https` falha na conexão com erro de certificado

- HTTPS usa cerca de 40 KB de heap a mais durante a conexão, por causa do TLS

| Função | O que faz | Ver |
|--------|-----------|-----|
| `esp_http_client_init` | cria o cliente com a URL e as opções | `functions/esp_http_client_init.md` |
| `esp_http_client_set_header` | adiciona um cabeçalho | `functions/esp_http_client_set_header.md` |
| `esp_http_client_set_post_field` | define o corpo de um POST | `functions/esp_http_client_set_post_field.md` |
| `esp_http_client_perform` | faz a requisição inteira | `functions/esp_http_client_perform.md` |
| `esp_http_client_open` | abre a conexão e envia os cabeçalhos | `functions/esp_http_client_open.md` |
| `esp_http_client_fetch_headers` | lê os cabeçalhos da resposta | `functions/esp_http_client_fetch_headers.md` |
| `esp_http_client_read` | lê um pedaço do corpo | `functions/esp_http_client_read.md` |
| `esp_http_client_get_status_code` | o código HTTP da resposta | `functions/esp_http_client_get_status_code.md` |
| `esp_http_client_get_content_length` | o tamanho do corpo informado pelo servidor | `functions/esp_http_client_get_content_length.md` |
| `esp_http_client_close` | fecha a conexão | `functions/esp_http_client_close.md` |
| `esp_http_client_cleanup` | libera o cliente | `functions/esp_http_client_cleanup.md` |

> A pilha de uma task que faz HTTPS precisa de pelo menos 8192 bytes. Com menos, o TLS estoura a pilha durante a conexão (ver `../freertos/tasks.md`)
