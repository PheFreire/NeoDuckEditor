**adc_cali_create_scheme_line_fitting**

> `esp_adc/adc_cali_scheme.h` — componente `esp_adc`

O `adc_cali_create_scheme_line_fitting` cria um esquema de calibração por ajuste linear para uma unidade e atenuação do ADC, lendo os dados de calibração gravados no chip na fábrica, e devolve o handle usado para converter leituras em milivolts

```c
#include "esp_adc/adc_cali_scheme.h"

esp_err_t adc_cali_create_scheme_line_fitting(const adc_cali_line_fitting_config_t *config,
                                              adc_cali_handle_t *ret_handle);
```

- `config`: ponteiro para a configuração

- `ret_handle`: onde o handle criado é gravado

```c
typedef struct {
    adc_unit_t unit_id;          // a unidade
    adc_atten_t atten;           // a mesma atenuação do canal
    adc_bitwidth_t bitwidth;     // a mesma resolução do canal
    uint32_t default_vref;       // só no ESP32, usado se o chip não tiver dados gravados
} adc_cali_line_fitting_config_t;
```

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, `ESP_ERR_NO_MEM`, ou `ESP_ERR_NOT_SUPPORTED` se o chip não tiver os dados de calibração gravados

> Uma calibração vale para uma combinação de unidade e atenuação. Canais com atenuações diferentes precisam de calibrações diferentes

---

```c
adc_cali_handle_t cali = NULL;

adc_cali_line_fitting_config_t cfg = {
    .unit_id = ADC_UNIT_1,
    .atten = ADC_ATTEN_DB_12,
    .bitwidth = ADC_BITWIDTH_DEFAULT,
};

esp_err_t err = adc_cali_create_scheme_line_fitting(&cfg, &cali);
if (err == ESP_ERR_NOT_SUPPORTED) {
    ESP_LOGW(TAG, "chip sem dados de calibração");
}
```

> Só existe nos chips com line fitting, como o ESP32 clássico. Nos outros a função nem é declarada (ver `../calibration.md`)
