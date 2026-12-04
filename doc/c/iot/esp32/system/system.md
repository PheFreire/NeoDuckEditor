**system**

> `esp_system.h`, `esp_err.h`, `esp_log.h`, `esp_timer.h`, `esp_sleep.h` — componentes `esp_system`, `log`, `esp_timer`

O `system` reúne os serviços básicos que todo firmware usa, independente dos periféricos: o tipo `esp_err_t` e as macros para tratar erros, o sistema de logs, os timers de alta resolução, o reinício do chip, as informações de memória e de hardware e os modos de economia de energia

```c
#include "esp_system.h"
#include "esp_log.h"
#include "esp_timer.h"

static const char *TAG = "sistema";

void app_main(void)
{
    ESP_LOGI(TAG, "reiniciou por: %d", esp_reset_reason());
    ESP_LOGI(TAG, "heap livre: %lu bytes", esp_get_free_heap_size());
    ESP_LOGI(TAG, "ligado há %lld us", esp_timer_get_time());
}
```

---

**Conteúdo**

| Assunto | O que cobre | Ver |
|---------|-------------|-----|
| erros | `esp_err_t`, códigos, `ESP_ERROR_CHECK` | `errors.md` |
| logs | `ESP_LOGx`, níveis, tags | `logging.md` |
| timers | `esp_timer`, callbacks periódicos e únicos, tempo desde o boot | `timers.md` |
| sleep | light sleep, deep sleep, fontes para acordar | `sleep.md` |
| chip e reinício | informações do chip, heap, motivo do reset, `esp_restart` | `chip-and-reset.md` |

- Cada função tem sua nota em `functions/`
