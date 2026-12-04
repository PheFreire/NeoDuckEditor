**esp_http_client_read**

> `esp_http_client.h` — componente `esp_http_client`

O `esp_http_client_read` lê um pedaço do corpo da resposta para um buffer do programa, esperando chegar dados da rede, e é chamado em loop até o corpo acabar

```c
#include "esp_http_client.h"

int esp_http_client_read(esp_http_client_handle_t client, char *buffer, int len);
```

- `client`: o handle do cliente

- `buffer`: onde copiar os bytes

- `len`: o máximo de bytes a ler

---

> Devolve quantos bytes foram lidos, `0` quando o corpo acabou, ou `-1` em caso de erro

> Pode devolver menos que `len` mesmo sem o corpo ter acabado. Só o `0` indica o fim

> Não coloca `\0` no final

---

```c
char pedaco[256];
int lidos;

while ((lidos = esp_http_client_read(cliente, pedaco, sizeof(pedaco))) > 0) {
    processar(pedaco, lidos);   // trata cada pedaço, sem guardar o corpo inteiro
}

if (lidos < 0) {
    ESP_LOGE(TAG, "erro lendo a resposta");
}
```

> Processar em pedaços permite baixar respostas maiores que a RAM livre, como um arquivo de firmware para atualização OTA
