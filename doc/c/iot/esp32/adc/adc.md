**adc**

> `esp_adc/adc_oneshot.h` — componente `esp_adc`

O ADC (Analog to Digital Converter) é o periférico que mede uma tensão analógica em um pino e transforma em um número inteiro, permitindo ler potenciômetros, sensores de luz, de temperatura analógicos, de umidade do solo e qualquer outro sinal que varia continuamente entre `0 V` e `3.3 V`

```c
#include "esp_adc/adc_oneshot.h"

void app_main(void)
{
    adc_oneshot_unit_handle_t adc;
    adc_oneshot_unit_init_cfg_t cfg_unidade = {
        .unit_id = ADC_UNIT_1,
    };
    ESP_ERROR_CHECK(adc_oneshot_new_unit(&cfg_unidade, &adc));

    adc_oneshot_chan_cfg_t cfg_canal = {
        .atten = ADC_ATTEN_DB_12,          // aceita até cerca de 3.1 V
        .bitwidth = ADC_BITWIDTH_DEFAULT,  // 12 bits no ESP32, de 0 a 4095
    };
    ESP_ERROR_CHECK(adc_oneshot_config_channel(adc, ADC_CHANNEL_6, &cfg_canal));   // GPIO 34

    while (1) {
        int bruto;
        ESP_ERROR_CHECK(adc_oneshot_read(adc, ADC_CHANNEL_6, &bruto));
        ESP_LOGI(TAG, "leitura: %d", bruto);
        vTaskDelay(pdMS_TO_TICKS(500));
    }
}
```

---

**Conteúdo**

| Assunto | O que cobre | Ver |
|---------|-------------|-----|
| atenuação | a faixa de tensão que o ADC consegue medir | `attenuation.md` |
| calibração | converter o valor bruto em milivolts corretos | `calibration.md` |

- Cada função tem sua nota em `functions/`

---

**Unidades e canais**

O ESP32 tem duas unidades de ADC, cada uma com canais fixos em pinos específicos:

| Canal | ADC1 | ADC2 |
|-------|------|------|
| `ADC_CHANNEL_0` | GPIO 36 | GPIO 4 |
| `ADC_CHANNEL_1` | GPIO 37 | GPIO 0 |
| `ADC_CHANNEL_2` | GPIO 38 | GPIO 2 |
| `ADC_CHANNEL_3` | GPIO 39 | GPIO 15 |
| `ADC_CHANNEL_4` | GPIO 32 | GPIO 13 |
| `ADC_CHANNEL_5` | GPIO 33 | GPIO 12 |
| `ADC_CHANNEL_6` | GPIO 34 | GPIO 14 |
| `ADC_CHANNEL_7` | GPIO 35 | GPIO 27 |
| `ADC_CHANNEL_8` | — | GPIO 25 |
| `ADC_CHANNEL_9` | — | GPIO 26 |

- O ADC2 é usado pelo Wi-Fi. Com o Wi-Fi ligado, o `adc_oneshot_read` em um canal do ADC2 falha com `ESP_ERR_TIMEOUT`. Use o ADC1 sempre que possível

- Os GPIO 37 e 38 não aparecem na maioria das placas

- O `adc_oneshot_io_to_channel` descobre a unidade e o canal a partir do número do GPIO (ver `functions/adc_oneshot_io_to_channel.md`)

---

**O valor bruto**

Com 12 bits, a leitura vai de `0` a `4095`. O `0` é a menor tensão da faixa e o `4095` a maior:

```text
0 V ─────────────────────────────────── 3.1 V   (atenuação de 12 dB)
0                                       4095
```

- O ADC do ESP32 não é linear nas pontas. Abaixo de cerca de `0.15 V` a leitura fica em `0`, e perto do máximo ela satura antes

- Para valores em milivolts confiáveis, use a calibração (ver `calibration.md`)

| Função | O que faz | Ver |
|--------|-----------|-----|
| `adc_oneshot_new_unit` | cria o handle de uma unidade | `functions/adc_oneshot_new_unit.md` |
| `adc_oneshot_config_channel` | configura atenuação e resolução de um canal | `functions/adc_oneshot_config_channel.md` |
| `adc_oneshot_read` | faz uma leitura bruta | `functions/adc_oneshot_read.md` |
| `adc_oneshot_del_unit` | libera a unidade | `functions/adc_oneshot_del_unit.md` |
| `adc_oneshot_io_to_channel` | converte GPIO em unidade e canal | `functions/adc_oneshot_io_to_channel.md` |
| `adc_cali_create_scheme_line_fitting` | cria a calibração | `functions/adc_cali_create_scheme_line_fitting.md` |
| `adc_cali_raw_to_voltage` | converte o bruto em milivolts | `functions/adc_cali_raw_to_voltage.md` |
| `adc_cali_delete_scheme_line_fitting` | libera a calibração | `functions/adc_cali_delete_scheme_line_fitting.md` |

> A API `adc1_get_raw` e `adc1_config_channel_atten`, presente em muitos exemplos antigos, é do ESP-IDF 4 e foi substituída pelo `adc_oneshot` no ESP-IDF 5
