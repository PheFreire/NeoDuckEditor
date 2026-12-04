**nvs_get_str**

> `nvs.h` — componente `nvs_flash`

O `nvs_get_str` lê uma string de uma chave para um buffer do programa, e também informa o tamanho necessário quando chamado sem buffer, permitindo alocar o espaço exato antes de ler

```c
#include "nvs.h"

esp_err_t nvs_get_str(nvs_handle_t handle, const char *key, char *out_value, size_t *length);
```

- `handle`: o handle aberto

- `key`: o nome da chave

- `out_value`: o buffer de destino, ou `NULL` para só descobrir o tamanho

- `length`: na entrada, o tamanho do buffer. Na saída, o tamanho da string com o `\0`

---

> Devolve `ESP_OK`, `ESP_ERR_NVS_NOT_FOUND`, `ESP_ERR_NVS_TYPE_MISMATCH`, ou `ESP_ERR_NVS_INVALID_LENGTH` se o buffer for pequeno demais

> Com buffer pequeno demais, nada é copiado. A string não é cortada como no `snprintf`

---

```c
char nome[32];
size_t tam = sizeof(nome);   // o tamanho do buffer entra no length

if (nvs_get_str(nvs, "nome", nome, &tam) == ESP_OK) {
    ESP_LOGI(TAG, "nome: %s (%zu bytes com o \\0)", nome, tam);
}
```

---

**Tamanho desconhecido**

```c
size_t tam = 0;
if (nvs_get_str(nvs, "servidor", NULL, &tam) == ESP_OK) {   // tam recebe o tamanho
    char *servidor = malloc(tam);
    nvs_get_str(nvs, "servidor", servidor, &tam);
    // usa servidor
    free(servidor);
}
```

> Esquecer de iniciar o `length` com o tamanho do buffer é o erro mais comum. Com `length` em `0` ou lixo, a função falha ou lê fora do buffer
