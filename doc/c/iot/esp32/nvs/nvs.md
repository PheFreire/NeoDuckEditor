**nvs**

> `nvs_flash.h`, `nvs.h` — componente `nvs_flash`

A NVS (Non Volatile Storage) é um armazenamento de chave e valor gravado em uma partição da flash, onde o programa guarda números, strings e blocos de bytes que continuam existindo depois de desligar a placa, como configurações, contadores e calibrações, e é também onde o Wi-Fi guarda os dados da última rede

```c
#include "nvs_flash.h"
#include "nvs.h"

void app_main(void)
{
    esp_err_t err = nvs_flash_init();
    if (err == ESP_ERR_NVS_NO_FREE_PAGES || err == ESP_ERR_NVS_NEW_VERSION_FOUND) {
        ESP_ERROR_CHECK(nvs_flash_erase());
        err = nvs_flash_init();
    }
    ESP_ERROR_CHECK(err);

    nvs_handle_t nvs;
    ESP_ERROR_CHECK(nvs_open("app", NVS_READWRITE, &nvs));

    int32_t boots = 0;
    nvs_get_i32(nvs, "boots", &boots);       // continua 0 se ainda não existir
    boots++;
    ESP_LOGI(TAG, "esta placa já ligou %ld vezes", boots);

    nvs_set_i32(nvs, "boots", boots);
    nvs_commit(nvs);                         // grava de verdade na flash
    nvs_close(nvs);
}
```

---

**Organização**

```text
partição nvs (24 KB na tabela padrão)
├── namespace "nvs.net80211"   →  usado pelo Wi-Fi
├── namespace "app"
│   ├── "boots"    →  int32_t 7
│   └── "nome"     →  string "estufa"
└── namespace "calibracao"
    └── "offset"   →  blob de 12 bytes
```

- Um **namespace** é um grupo de chaves, como uma pasta. Cada módulo do programa pode ter o seu, sem conflito de nomes

- Nomes de namespace e de chave têm no máximo 15 caracteres

- Cada chave guarda um valor de um tipo. Ler com o tipo errado devolve `ESP_ERR_NVS_TYPE_MISMATCH`

---

**Ciclo de uso**

```text
nvs_flash_init   →  uma vez no boot, monta a partição
nvs_open         →  abre um namespace, devolve o handle
nvs_get_... / nvs_set_...
nvs_commit       →  garante que as escritas foram para a flash
nvs_close        →  libera o handle
```

| Função | O que faz | Ver |
|--------|-----------|-----|
| `nvs_flash_init` | monta a partição NVS | `functions/nvs_flash_init.md` |
| `nvs_flash_erase` | apaga a partição inteira | `functions/nvs_flash_erase.md` |
| `nvs_open` | abre um namespace | `functions/nvs_open.md` |
| `nvs_close` | fecha o handle | `functions/nvs_close.md` |
| `nvs_commit` | confirma as escritas | `functions/nvs_commit.md` |
| `nvs_set_i32` | grava um inteiro | `functions/nvs_set_i32.md` |
| `nvs_get_i32` | lê um inteiro | `functions/nvs_get_i32.md` |
| `nvs_set_str` | grava uma string | `functions/nvs_set_str.md` |
| `nvs_get_str` | lê uma string | `functions/nvs_get_str.md` |
| `nvs_set_blob` | grava um bloco de bytes, como uma struct | `functions/nvs_set_blob.md` |
| `nvs_get_blob` | lê um bloco de bytes | `functions/nvs_get_blob.md` |
| `nvs_erase_key` | apaga uma chave | `functions/nvs_erase_key.md` |

---

**Desgaste da flash**

- Cada setor da flash aguenta cerca de 100 mil apagamentos. A NVS espalha as escritas pela partição para durar mais, mas não faz milagre

- Gravar um contador a cada segundo dá mais de 30 milhões de escritas por ano. Grave só quando o valor mudar e com um intervalo razoável, como a cada minuto ou ao desligar

> A NVS foi feita para valores pequenos e que mudam pouco. Para arquivos, logs grandes ou dados que mudam o tempo todo, use um sistema de arquivos em uma partição própria, como o SPIFFS ou o FAT, que o ESP-IDF também oferece
