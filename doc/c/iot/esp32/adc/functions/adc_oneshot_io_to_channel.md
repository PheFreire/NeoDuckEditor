**adc_oneshot_io_to_channel**

> `esp_adc/adc_oneshot.h` — componente `esp_adc`

O `adc_oneshot_io_to_channel` descobre a qual unidade e a qual canal do ADC um GPIO pertence, evitando consultar a tabela de pinos à mão e deixando o código escrito pelo número do pino

```c
#include "esp_adc/adc_oneshot.h"

esp_err_t adc_oneshot_io_to_channel(int io_num, adc_unit_t *unit_id, adc_channel_t *channel);
```

- `io_num`: o número do GPIO

- `unit_id`: onde gravar a unidade

- `channel`: onde gravar o canal

---

> Devolve `ESP_OK`, ou `ESP_ERR_NOT_FOUND` se o GPIO não tiver função de ADC

---

```c
adc_unit_t unidade;
adc_channel_t canal;

if (adc_oneshot_io_to_channel(34, &unidade, &canal) == ESP_OK) {
    ESP_LOGI(TAG, "GPIO 34 é o canal %d do ADC%d", canal, unidade + 1);   // canal 6 do ADC1
}
```

> O `adc_unit_t` começa em `0` para o ADC1, por isso o `+ 1` no log. O caminho contrário, de canal para GPIO, é o `adc_oneshot_channel_to_io`
