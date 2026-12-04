**adc_cali_delete_scheme_line_fitting**

> `esp_adc/adc_cali_scheme.h` — componente `esp_adc`

O `adc_cali_delete_scheme_line_fitting` libera um esquema de calibração por ajuste linear criado com `adc_cali_create_scheme_line_fitting`

```c
#include "esp_adc/adc_cali_scheme.h"

esp_err_t adc_cali_delete_scheme_line_fitting(adc_cali_handle_t handle);
```

- `handle`: o handle da calibração

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` com handle inválido

---

```c
if (cali != NULL) {
    adc_cali_delete_scheme_line_fitting(cali);
    cali = NULL;
}
adc_oneshot_del_unit(adc1);
```

> Como a unidade do ADC, a calibração costuma existir durante todo o programa. Só libere quando o ADC deixar de ser usado de vez
