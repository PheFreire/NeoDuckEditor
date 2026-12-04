**adc_oneshot_new_unit**

> `esp_adc/adc_oneshot.h` — componente `esp_adc`

O `adc_oneshot_new_unit` cria o handle de uma unidade do ADC no modo oneshot, em que cada leitura é pedida pelo programa com `adc_oneshot_read`, e é o primeiro passo para usar qualquer canal daquela unidade

```c
#include "esp_adc/adc_oneshot.h"

esp_err_t adc_oneshot_new_unit(const adc_oneshot_unit_init_cfg_t *init_config,
                               adc_oneshot_unit_handle_t *ret_unit);
```

- `init_config`: ponteiro para a configuração da unidade

- `ret_unit`: onde o handle criado é gravado

```c
typedef struct {
    adc_unit_t unit_id;                    // ADC_UNIT_1 ou ADC_UNIT_2
    adc_oneshot_clk_src_t clk_src;         // 0 para o padrão
    adc_ulp_mode_t ulp_mode;               // ADC_ULP_MODE_DISABLE, o padrão
} adc_oneshot_unit_init_cfg_t;
```

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, `ESP_ERR_NO_MEM`, ou `ESP_ERR_NOT_FOUND` se a unidade já foi criada

> Cada unidade só pode ser criada uma vez. Vários canais da mesma unidade usam o mesmo handle

---

```c
static adc_oneshot_unit_handle_t adc1;

void iniciar_adc(void)
{
    adc_oneshot_unit_init_cfg_t cfg = {
        .unit_id = ADC_UNIT_1,
    };
    ESP_ERROR_CHECK(adc_oneshot_new_unit(&cfg, &adc1));
}
```

> Guarde o handle em uma variável `static` ou global e compartilhe entre os módulos. Um segundo `adc_oneshot_new_unit` da mesma unidade em outro arquivo falha com `ESP_ERR_NOT_FOUND`
