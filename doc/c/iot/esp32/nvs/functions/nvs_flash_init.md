**nvs_flash_init**

> `nvs_flash.h` — componente `nvs_flash`

O `nvs_flash_init` monta a partição NVS padrão, lendo as páginas gravadas na flash e preparando o índice de chaves, e precisa ser chamado uma vez no início do programa antes de qualquer uso da NVS ou do Wi-Fi

```c
#include "nvs_flash.h"

esp_err_t nvs_flash_init(void);
```

---

> Devolve `ESP_OK`, `ESP_ERR_NVS_NO_FREE_PAGES` se a partição está cheia ou corrompida, `ESP_ERR_NVS_NEW_VERSION_FOUND` se foi gravada por uma versão mais nova do ESP-IDF, ou `ESP_ERR_NOT_FOUND` se não existe partição NVS na tabela

> O Wi-Fi usa a NVS. Sem o `nvs_flash_init`, o `esp_wifi_init` falha

---

**O padrão de inicialização**

Os dois primeiros erros são resolvidos apagando a partição e tentando de novo. Esse trecho aparece em quase todo exemplo do ESP-IDF:

```c
esp_err_t err = nvs_flash_init();
if (err == ESP_ERR_NVS_NO_FREE_PAGES || err == ESP_ERR_NVS_NEW_VERSION_FOUND) {
    ESP_LOGW(TAG, "NVS com problema, apagando");
    ESP_ERROR_CHECK(nvs_flash_erase());
    err = nvs_flash_init();
}
ESP_ERROR_CHECK(err);
```

> Apagar a partição perde todos os valores guardados, inclusive as configurações do programa. Para dados que não podem ser perdidos, avise no log ou guarde uma cópia em outro lugar
