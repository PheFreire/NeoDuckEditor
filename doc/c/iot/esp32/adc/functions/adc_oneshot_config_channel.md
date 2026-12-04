**adc_oneshot_config_channel**

> `esp_adc/adc_oneshot.h` — componente `esp_adc`

O `adc_oneshot_config_channel` configura um canal de uma unidade do ADC, escolhendo a atenuação, que define a faixa de tensão medida, e a resolução da leitura

```c
#include "esp_adc/adc_oneshot.h"

esp_err_t adc_oneshot_config_channel(adc_oneshot_unit_handle_t handle,
                                     adc_channel_t channel,
                                     const adc_oneshot_chan_cfg_t *config);
```

- `handle`: o handle da unidade

- `channel`: o canal, de `ADC_CHANNEL_0` a `ADC_CHANNEL_9`

- `config`: ponteiro para a configuração do canal

```c
typedef struct {
    adc_atten_t atten;            // ADC_ATTEN_DB_0, _2_5, _6 ou _12
    adc_bitwidth_t bitwidth;      // ADC_BITWIDTH_DEFAULT ou ADC_BITWIDTH_9 a ADC_BITWIDTH_12
} adc_oneshot_chan_cfg_t;
```

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_ARG` se o canal não existir na unidade

> Configura o pino do canal para a função analógica. Não precisa de `gpio_config`

---

```c
adc_oneshot_chan_cfg_t cfg = {
    .atten = ADC_ATTEN_DB_12,
    .bitwidth = ADC_BITWIDTH_DEFAULT,
};
ESP_ERROR_CHECK(adc_oneshot_config_channel(adc1, ADC_CHANNEL_6, &cfg));   // GPIO 34
ESP_ERROR_CHECK(adc_oneshot_config_channel(adc1, ADC_CHANNEL_7, &cfg));   // GPIO 35
```

> A atenuação escolhida aqui precisa ser a mesma usada na calibração do canal, senão a conversão para milivolts sai errada (ver `../attenuation.md`)
