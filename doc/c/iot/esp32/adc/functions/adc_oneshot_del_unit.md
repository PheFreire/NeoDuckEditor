**adc_oneshot_del_unit**

> `esp_adc/adc_oneshot.h` — componente `esp_adc`

O `adc_oneshot_del_unit` libera uma unidade do ADC criada com `adc_oneshot_new_unit`, permitindo que ela seja criada de novo ou usada em outro modo

```c
#include "esp_adc/adc_oneshot.h"

esp_err_t adc_oneshot_del_unit(adc_oneshot_unit_handle_t handle);
```

- `handle`: o handle da unidade

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` com handle inválido

> Depois dele, o handle não pode ser usado

---

```c
adc_oneshot_del_unit(adc1);
adc1 = NULL;
```

> Antes de liberar a unidade, libere também a calibração criada para ela com `adc_cali_delete_scheme_line_fitting` (ver `adc_cali_delete_scheme_line_fitting.md`)
