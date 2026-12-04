**ledc_fade_func_install**

> `driver/ledc.h` — componente `esp_driver_ledc`

O `ledc_fade_func_install` instala o serviço de fade do LEDC, alocando a interrupção e os recursos que o driver usa para acompanhar o fim de cada fade

```c
#include "driver/ledc.h"

esp_err_t ledc_fade_func_install(int intr_alloc_flags);
```

- `intr_alloc_flags`: opções de alocação da interrupção. `0` para o padrão

---

> Devolve `ESP_OK`, `ESP_ERR_NO_MEM`, `ESP_ERR_NOT_FOUND` se não houver interrupção livre, ou `ESP_ERR_INVALID_STATE` se já estiver instalado

> Precisa ser chamado uma vez, antes de qualquer `ledc_set_fade_with_time` ou `ledc_fade_start`

---

```c
ESP_ERROR_CHECK(ledc_timer_config(&timer));
ESP_ERROR_CHECK(ledc_channel_config(&canal));
ESP_ERROR_CHECK(ledc_fade_func_install(0));
```

> O `ledc_fade_func_uninstall` libera o serviço quando o fade não for mais usado
