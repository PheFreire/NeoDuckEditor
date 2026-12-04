**ESP_ERROR_CHECK**

> `esp_err.h` — componente `esp_common`

O `ESP_ERROR_CHECK` é uma macro que executa uma chamada que devolve `esp_err_t` e, se o resultado não for `ESP_OK`, mostra no monitor o código do erro, o arquivo, a linha e a expressão que falhou e chama o `abort`, reiniciando o chip

```c
#include "esp_err.h"

ESP_ERROR_CHECK(x);
```

- `x`: uma expressão que devolve `esp_err_t`, normalmente a própria chamada da função

---

> Não devolve nada. É uma instrução, e não pode ser usada como valor em um `if` ou em uma atribuição

> Quando o erro acontece, o chip reinicia. O programa não tem chance de tratar a falha

> Com as asserções desligadas no `menuconfig` (`Compiler options` e `Assertion level`), a verificação some, mas a chamada `x` continua sendo executada

---

```c
ESP_ERROR_CHECK(gpio_config(&cfg));
ESP_ERROR_CHECK(nvs_flash_init());
ESP_ERROR_CHECK(esp_wifi_start());
```

```text
ESP_ERROR_CHECK failed: esp_err_t 0x102 (ESP_ERR_INVALID_ARG) at 0x400d2a4c
file: "./main/main.c" line 18
func: app_main
expression: gpio_config(&cfg)

abort() was called at PC 0x40086a1f on core 0
```

---

**ESP_ERROR_CHECK_WITHOUT_ABORT**

A variação sem abort mostra a mesma mensagem, mas devolve o código e deixa o programa continuar:

```c
esp_err_t err = ESP_ERROR_CHECK_WITHOUT_ABORT(i2c_master_transmit(sensor, cmd, 1, 100));
if (err != ESP_OK) {
    // a mensagem já apareceu no monitor, aqui o programa decide o que fazer
}
```

> Use o `ESP_ERROR_CHECK` para erros que indicam bug no código ou hardware faltando, como na configuração dos periféricos no início do programa. Para falhas que podem acontecer em uso normal, como um sensor que não respondeu ou a rede caindo, teste o valor e trate (ver `../errors.md`)
