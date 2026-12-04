**Calibração**

> `esp_adc/adc_cali.h`, `esp_adc/adc_cali_scheme.h` — componente `esp_adc`

A calibração do ADC converte o valor bruto lido em uma tensão em milivolts, corrigindo as diferenças de fabricação de cada chip com dados gravados nele na fábrica, o que torna a leitura de um ESP32 comparável com a de outro

> Dois ESP32 lendo a mesma tensão podem devolver valores brutos diferentes em até 10%. A calibração compensa isso, e é por ela que a medida em milivolts é confiável

---

```c
#include "esp_adc/adc_oneshot.h"
#include "esp_adc/adc_cali.h"
#include "esp_adc/adc_cali_scheme.h"

adc_cali_handle_t cali = NULL;

adc_cali_line_fitting_config_t cfg_cali = {
    .unit_id = ADC_UNIT_1,
    .atten = ADC_ATTEN_DB_12,           // a mesma do canal
    .bitwidth = ADC_BITWIDTH_DEFAULT,
};
esp_err_t err = adc_cali_create_scheme_line_fitting(&cfg_cali, &cali);
if (err != ESP_OK) {
    ESP_LOGW(TAG, "sem calibração, usando valores brutos");
    cali = NULL;
}

int bruto, mv;
adc_oneshot_read(adc, ADC_CHANNEL_6, &bruto);

if (cali != NULL) {
    adc_cali_raw_to_voltage(cali, bruto, &mv);
    ESP_LOGI(TAG, "bruto %d, %d mV", bruto, mv);
}
```

---

**Esquemas**

| Esquema | Chips |
|---------|-------|
| line fitting | ESP32, ESP32-S2 |
| curve fitting | ESP32-S3, ESP32-C3, ESP32-C6 e os mais novos |

- O ESP32 clássico só suporta line fitting

- O código que precisa funcionar em vários chips usa as macros `ADC_CALI_SCHEME_LINE_FITTING_SUPPORTED` e `ADC_CALI_SCHEME_CURVE_FITTING_SUPPORTED` para escolher

```c
#if ADC_CALI_SCHEME_CURVE_FITTING_SUPPORTED
    adc_cali_curve_fitting_config_t c = { .unit_id = ADC_UNIT_1, .atten = ADC_ATTEN_DB_12, .bitwidth = ADC_BITWIDTH_DEFAULT };
    adc_cali_create_scheme_curve_fitting(&c, &cali);
#elif ADC_CALI_SCHEME_LINE_FITTING_SUPPORTED
    adc_cali_line_fitting_config_t l = { .unit_id = ADC_UNIT_1, .atten = ADC_ATTEN_DB_12, .bitwidth = ADC_BITWIDTH_DEFAULT };
    adc_cali_create_scheme_line_fitting(&l, &cali);
#endif
```

---

**Reduzindo o ruído**

Leituras seguidas do mesmo sinal variam alguns valores para cima e para baixo. Uma média de várias leituras estabiliza o resultado:

```c
static int ler_media_mv(int amostras)
{
    int soma = 0;
    for (int i = 0; i < amostras; i++) {
        int bruto;
        adc_oneshot_read(adc, ADC_CHANNEL_6, &bruto);
        soma += bruto;
    }

    int mv;
    adc_cali_raw_to_voltage(cali, soma / amostras, &mv);
    return mv;
}
```

> Um capacitor de 100 nF entre o pino do ADC e o `GND`, o mais perto possível do chip, reduz o ruído no hardware e combina bem com a média no software
