**esp_err_to_name**

> `esp_err.h` — componente `esp_common`

O `esp_err_to_name` transforma um código `esp_err_t` no nome da constante correspondente, como `ESP_ERR_TIMEOUT`, para mostrar o erro em um log de forma legível em vez de um número

```c
#include "esp_err.h"

const char *esp_err_to_name(esp_err_t code);
```

- `code`: o código de erro

---

> Devolve uma string constante com o nome do código, como `"ESP_OK"` ou `"ESP_ERR_NO_MEM"`. A string não deve ser modificada nem liberada

> Para um código que ele não conhece, devolve `"UNKNOWN ERROR"`

---

```c
esp_err_t err = uart_driver_install(UART_NUM_2, 1024, 0, 0, NULL, 0);
if (err != ESP_OK) {
    ESP_LOGE(TAG, "uart_driver_install falhou: %s (0x%x)", esp_err_to_name(err), err);
}
```

```text
E (320) app: uart_driver_install falhou: ESP_ERR_INVALID_STATE (0x103)
```

> A tabela de nomes ocupa alguns KB de flash. Ela pode ser removida no `menuconfig` com a opção `Enable lookup of error code strings` desligada, e nesse caso o `esp_err_to_name` devolve só `"UNKNOWN ERROR"`. O `esp_err_to_name_r` faz o mesmo escrevendo em um buffer do programa
