**esp_log_level_set**

> `esp_log.h` — componente `log`

O `esp_log_level_set` muda, durante a execução, o nível de log de uma tag, permitindo esconder as mensagens de um componente barulhento ou mostrar o debug só de uma parte do programa

```c
#include "esp_log.h"

void esp_log_level_set(const char *tag, esp_log_level_t level);
```

- `tag`: a tag a configurar, ou `"*"` para todas

- `level`: o novo nível, um de `ESP_LOG_NONE`, `ESP_LOG_ERROR`, `ESP_LOG_WARN`, `ESP_LOG_INFO`, `ESP_LOG_DEBUG` e `ESP_LOG_VERBOSE`

---

> Não devolve nada

> Mostra as mensagens do nível escolhido e dos mais importantes. Com `ESP_LOG_WARN`, aparecem os avisos e os erros

> Não consegue mostrar níveis acima do `Maximum log verbosity` do `menuconfig`, porque essas mensagens nem estão no firmware

---

```c
esp_log_level_set("wifi", ESP_LOG_WARN);     // o Wi-Fi só mostra avisos e erros
esp_log_level_set("sensor", ESP_LOG_DEBUG);  // o sensor mostra até o debug
esp_log_level_set("*", ESP_LOG_ERROR);       // todo o resto só mostra erros
```

> Configurar o `"*"` depois de configurar tags específicas sobrescreve o nível delas. Configure o `"*"` primeiro e as tags específicas depois
