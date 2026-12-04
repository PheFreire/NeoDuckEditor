**Logs**

> `esp_log.h` — componente `log`

O sistema de logs do ESP-IDF escreve mensagens formatadas na saída serial com um nível de importância, o tempo desde o boot e uma tag que identifica quem escreveu, permitindo filtrar por nível e por tag sem tirar as chamadas do código

```c
#include "esp_log.h"

static const char *TAG = "sensor";

ESP_LOGE(TAG, "falha na leitura: %s", esp_err_to_name(err));
ESP_LOGW(TAG, "temperatura alta: %.1f", temp);
ESP_LOGI(TAG, "iniciado no pino %d", pino);
ESP_LOGD(TAG, "valor bruto: %d", bruto);
ESP_LOGV(TAG, "entrando em ler()");
```

```text
E (1250) sensor: falha na leitura: ESP_ERR_TIMEOUT
W (1260) sensor: temperatura alta: 41.5
I (1270) sensor: iniciado no pino 4
```

---

**Níveis**

| Macro | Nível | Cor no monitor | Uso |
|-------|-------|----------------|-----|
| `ESP_LOGE` | erro | vermelho | algo falhou |
| `ESP_LOGW` | aviso | amarelo | algo estranho, mas o programa segue |
| `ESP_LOGI` | info | verde | eventos normais, como iniciar e conectar |
| `ESP_LOGD` | debug | branco | detalhes para depuração |
| `ESP_LOGV` | verbose | branco | tudo, até entradas de função |

- O nível padrão é `Info`. `ESP_LOGD` e `ESP_LOGV` não aparecem sem mudar o nível

- O `menuconfig` tem duas opções em `Component config` e `Log`: o `Default log verbosity`, nível com que o programa começa, e o `Maximum log verbosity`, o maior nível que entra no firmware. Por padrão os dois são iguais

- Mensagens acima do nível máximo são removidas na compilação e não custam nada no firmware

- Em tempo de execução, `esp_log_level_set` muda o nível de uma tag, mas não consegue subir acima do máximo compilado (ver `functions/esp_log_level_set.md`)

---

**A tag**

- A tag é uma string que identifica a origem da mensagem, normalmente o nome do arquivo ou do módulo

- Declare uma por arquivo como `static const char *TAG`, para todas as mensagens do arquivo usarem a mesma

- Os componentes do ESP-IDF usam as próprias tags, como `wifi`, `gpio` e `nvs`, e podem ser silenciados pela tag

---

**printf ou ESP_LOGx**

| | `printf` | `ESP_LOGx` |
|-|----------|------------|
| tempo e tag | não | sim |
| filtro por nível e por tag | não | sim |
| quebra de linha | precisa do `\n` | adicionada sozinha |
| removível na compilação | não | sim, acima do nível máximo |

> As macros de log não podem ser usadas dentro de uma ISR. Elas usam um lock interno e podem esperar, o que não é permitido em interrupção. Em ISR, envie o dado para uma task por uma fila e faça o log nela (ver `../gpio/interrupts.md`)
