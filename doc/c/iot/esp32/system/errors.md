**Erros**

> `esp_err.h` — componente `esp_common`

Quase toda função do ESP-IDF devolve um `esp_err_t`, um inteiro que vale `ESP_OK` quando deu certo e um código de erro quando falhou, sem usar o `errno`, e o programa decide o que fazer com esse valor: abortar com `ESP_ERROR_CHECK`, mostrar a mensagem com `esp_err_to_name` ou tratar o caso

```c
typedef int esp_err_t;
```

---

**Códigos mais comuns**

| Código | Valor | Significa |
|--------|-------|-----------|
| `ESP_OK` | `0` | sucesso |
| `ESP_FAIL` | `-1` | falha genérica |
| `ESP_ERR_NO_MEM` | `0x101` | faltou memória |
| `ESP_ERR_INVALID_ARG` | `0x102` | parâmetro inválido, como um pino que não existe |
| `ESP_ERR_INVALID_STATE` | `0x103` | a ordem de chamada está errada, como iniciar duas vezes ou usar antes de iniciar |
| `ESP_ERR_INVALID_SIZE` | `0x104` | tamanho inválido |
| `ESP_ERR_NOT_FOUND` | `0x105` | o item pedido não existe |
| `ESP_ERR_NOT_SUPPORTED` | `0x106` | a operação não existe neste chip ou modo |
| `ESP_ERR_TIMEOUT` | `0x107` | o tempo de espera acabou |

- Cada componente tem uma faixa própria de códigos, como `ESP_ERR_NVS_NOT_FOUND` (`0x1102`) e `ESP_ERR_WIFI_NOT_INIT` (`0x3001`)

---

**Três formas de tratar**

```c
// 1. abortar: erros que não deveriam acontecer, normalmente na configuração
ESP_ERROR_CHECK(gpio_config(&cfg));

// 2. mostrar e seguir: erros que não impedem o resto do programa
esp_err_t err = i2c_master_transmit(sensor, dados, 2, 100);
if (err != ESP_OK) {
    ESP_LOGW(TAG, "sensor não respondeu: %s", esp_err_to_name(err));
}

// 3. tratar: erros que são resultados esperados
err = nvs_get_i32(nvs, "contador", &contador);
if (err == ESP_ERR_NVS_NOT_FOUND) {
    contador = 0;  // primeira vez, o valor ainda não existe
}
```

| Situação | Forma |
|----------|-------|
| configuração no início, `gpio_config`, `uart_driver_install` | `ESP_ERROR_CHECK` |
| comunicação com sensor, rede, algo externo que pode falhar | testar e mostrar com `esp_err_to_name` |
| valor que pode não existir, tempo de espera esgotado | testar o código específico |

> O `ESP_ERROR_CHECK` reinicia o chip quando falha. Usar ele em uma leitura de sensor que às vezes falha transforma um problema passageiro em um reinício (ver `functions/ESP_ERROR_CHECK.md`)

---

**Propagando erros nas suas funções**

Funções do programa podem seguir o mesmo padrão e devolver `esp_err_t`:

```c
static esp_err_t iniciar_hardware(void)
{
    esp_err_t err = gpio_config(&cfg_led);
    if (err != ESP_OK) {
        return err;
    }

    err = uart_driver_install(UART_NUM_2, 1024, 0, 0, NULL, 0);
    if (err != ESP_OK) {
        return err;
    }

    return ESP_OK;
}

void app_main(void)
{
    ESP_ERROR_CHECK(iniciar_hardware());
}
```

- O `esp_check.h` tem a macro `ESP_RETURN_ON_ERROR(chamada, TAG, "mensagem")`, que faz o `if` e o `return` com log em uma linha só
