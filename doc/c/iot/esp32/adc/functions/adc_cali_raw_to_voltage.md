**adc_cali_raw_to_voltage**

> `esp_adc/adc_cali.h` — componente `esp_adc`

O `adc_cali_raw_to_voltage` converte um valor bruto lido pelo `adc_oneshot_read` na tensão em milivolts, aplicando a calibração do chip criada para aquela unidade e atenuação

```c
#include "esp_adc/adc_cali.h"

esp_err_t adc_cali_raw_to_voltage(adc_cali_handle_t handle, int raw, int *voltage);
```

- `handle`: o handle da calibração

- `raw`: o valor bruto lido

- `voltage`: onde gravar a tensão em milivolts

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` com handle inválido

> Funciona com qualquer esquema, line fitting ou curve fitting. O mesmo código serve para todos os chips

---

```c
int bruto, mv;

adc_oneshot_read(adc1, ADC_CHANNEL_6, &bruto);
adc_cali_raw_to_voltage(cali, bruto, &mv);

float volts = mv / 1000.0f;
ESP_LOGI(TAG, "%.3f V", volts);
```

> O handle precisa ter sido criado com a mesma atenuação do canal lido. Converter uma leitura de `ADC_ATTEN_DB_0` com uma calibração de `ADC_ATTEN_DB_12` dá um valor quatro vezes maior que o real
