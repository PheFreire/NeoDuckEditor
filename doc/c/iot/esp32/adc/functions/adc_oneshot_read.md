**adc_oneshot_read**

> `esp_adc/adc_oneshot.h` — componente `esp_adc`

O `adc_oneshot_read` faz uma conversão no canal escolhido e devolve o valor bruto medido, um inteiro proporcional à tensão no pino dentro da faixa da atenuação configurada

```c
#include "esp_adc/adc_oneshot.h"

esp_err_t adc_oneshot_read(adc_oneshot_unit_handle_t handle,
                           adc_channel_t chan,
                           int *out_raw);
```

- `handle`: o handle da unidade

- `chan`: o canal, já configurado com `adc_oneshot_config_channel`

- `out_raw`: onde o valor lido é gravado

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, ou `ESP_ERR_TIMEOUT` quando o ADC2 está ocupado pelo Wi-Fi

> O valor vai de `0` a `4095` com a resolução padrão de 12 bits

> Cada leitura leva alguns microssegundos, a task espera ela terminar

> Não pode ser usado em ISR

---

```c
int bruto;
if (adc_oneshot_read(adc1, ADC_CHANNEL_6, &bruto) == ESP_OK) {
    int porcentagem = bruto * 100 / 4095;
    ESP_LOGI(TAG, "potenciômetro em %d%%", porcentagem);
}
```

> Para converter em milivolts, passe o valor bruto para o `adc_cali_raw_to_voltage` (ver `adc_cali_raw_to_voltage.md`)
