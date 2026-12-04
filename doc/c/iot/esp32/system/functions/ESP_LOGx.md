**ESP_LOGE, ESP_LOGW, ESP_LOGI, ESP_LOGD, ESP_LOGV**

> `esp_log.h` — componente `log`

As macros `ESP_LOGx` escrevem uma mensagem formatada no log com um nível de importância e uma tag, adicionando a letra do nível, o tempo em milissegundos desde o boot, a cor no monitor e a quebra de linha, e só aparecem quando o nível da tag permite

```c
#include "esp_log.h"

ESP_LOGE(tag, format, ...);   // erro
ESP_LOGW(tag, format, ...);   // aviso
ESP_LOGI(tag, format, ...);   // info
ESP_LOGD(tag, format, ...);   // debug
ESP_LOGV(tag, format, ...);   // verbose
```

- `tag`: string que identifica quem escreveu, normalmente a `TAG` do arquivo

- `format`: o texto com especificadores, como no `printf`

- `...`: os valores dos especificadores

---

> Não devolve nada

> Adiciona o `\n` no final. Colocar um `\n` no `format` gera uma linha vazia a mais

> Mensagens com nível acima do máximo do `menuconfig` são removidas na compilação, e os argumentos nem são avaliados

> Não pode ser usada em ISR. Para log dentro de interrupção existe o `ESP_DRAM_LOGx`, mas o certo é passar o dado para uma task (ver `../../gpio/interrupts.md`)

---

```c
static const char *TAG = "motor";

ESP_LOGI(TAG, "velocidade: %d rpm", rpm);
ESP_LOGW(TAG, "corrente alta: %.2f A", corrente);
```

```text
I (5120) motor: velocidade: 1200 rpm
W (5130) motor: corrente alta: 1.85 A
```

---

**Tipos e especificadores**

No ESP-IDF 5.x o `uint32_t` e o `int32_t` são `unsigned long` e `long`, e o compilador avisa quando o especificador não bate:

| Tipo | Especificador |
|------|---------------|
| `int`, `esp_err_t` | `%d` |
| `uint32_t` | `%lu` ou `%" PRIu32 "` |
| `int32_t` | `%ld` ou `%" PRId32 "` |
| `int64_t` | `%lld` |
| `size_t` | `%zu` |
| `float`, `double` | `%f`, `%.2f` |

```c
#include <inttypes.h>

uint32_t heap = esp_get_free_heap_size();
ESP_LOGI(TAG, "heap: %" PRIu32, heap);  // funciona em qualquer versão e compilador
```

> Uma string longa ou muitos logs dentro de um loop rápido ocupam a UART, que transmite cerca de 11 KB por segundo em 115200 baud. Log demais deixa o programa lento, porque a task espera a UART esvaziar
