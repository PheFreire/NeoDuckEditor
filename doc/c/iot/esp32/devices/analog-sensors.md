**Potenciômetro e LDR**

> dispositivo externo — componente `esp_adc`

O potenciômetro e o LDR são lidos pelo ADC do ESP32 como uma tensão de `0 V` a cerca de `3.1 V`, e com a calibração ligada o código recebe o valor em milivolts, que vira uma posição de `0` a `100%` no potenciômetro e, com a conta do divisor de tensão, a resistência do LDR e uma indicação de claro ou escuro com histerese

> Os componentes, a ligação em divisor de tensão e a conta da resistência estão em `doc/c/iot/hardware/sensors/potentiometer.md` e `doc/c/iot/hardware/sensors/ldr.md`

---

**Ligação**

```text
potenciômetro: pontas em 3.3 V e GND, cursor no GPIO 34

3.3 V ──[ LDR ]──┬──[ 10k ]── GND
                 │
              GPIO 35
```

- Os dois pinos são do ADC1, que funciona junto com o Wi-Fi. O ADC2 fica indisponível com o Wi-Fi ligado (ver `../adc/adc.md`)

---

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "esp_adc/adc_oneshot.h"
#include "esp_adc/adc_cali.h"
#include "esp_adc/adc_cali_scheme.h"
#include "esp_log.h"

#define CANAL_POT ADC_CHANNEL_6          // GPIO 34
#define CANAL_LDR ADC_CHANNEL_7          // GPIO 35
#define R_FIXO_LDR 10000                 // o resistor de baixo do divisor
#define VREF_MV 3300

static const char *TAG = "analogico";
static adc_oneshot_unit_handle_t adc;
static adc_cali_handle_t cali;

static void adc_iniciar(void)
{
    adc_oneshot_unit_init_cfg_t cfg_unidade = { .unit_id = ADC_UNIT_1 };
    ESP_ERROR_CHECK(adc_oneshot_new_unit(&cfg_unidade, &adc));

    adc_oneshot_chan_cfg_t cfg_canal = {
        .atten = ADC_ATTEN_DB_12,
        .bitwidth = ADC_BITWIDTH_DEFAULT,
    };
    ESP_ERROR_CHECK(adc_oneshot_config_channel(adc, CANAL_POT, &cfg_canal));
    ESP_ERROR_CHECK(adc_oneshot_config_channel(adc, CANAL_LDR, &cfg_canal));

    adc_cali_line_fitting_config_t cfg_cali = {
        .unit_id = ADC_UNIT_1,
        .atten = ADC_ATTEN_DB_12,
        .bitwidth = ADC_BITWIDTH_DEFAULT,
    };
    ESP_ERROR_CHECK(adc_cali_create_scheme_line_fitting(&cfg_cali, &cali));
}

// média de várias leituras, em milivolts
static int ler_mv(adc_channel_t canal)
{
    int soma = 0;
    for (int i = 0; i < 16; i++) {
        int bruto, mv;
        ESP_ERROR_CHECK(adc_oneshot_read(adc, canal, &bruto));
        ESP_ERROR_CHECK(adc_cali_raw_to_voltage(cali, bruto, &mv));
        soma += mv;
    }
    return soma / 16;
}

void app_main(void)
{
    adc_iniciar();
    bool escuro = false;

    while (1) {
        int mv_pot = ler_mv(CANAL_POT);
        int posicao = mv_pot * 100 / 3100;   // a leitura máxima fica perto de 3.1 V
        if (posicao > 100) posicao = 100;

        int mv_ldr = ler_mv(CANAL_LDR);
        // LDR em cima, resistor fixo embaixo: R_ldr = R_fixo * (Vref - V) / V
        int r_ldr = mv_ldr > 0 ? R_FIXO_LDR * (VREF_MV - mv_ldr) / mv_ldr : -1;

        // histerese: escurece abaixo de 800 mV, clareia acima de 1200 mV
        if (!escuro && mv_ldr < 800) {
            escuro = true;
        } else if (escuro && mv_ldr > 1200) {
            escuro = false;
        }

        ESP_LOGI(TAG, "pot %d%%, LDR %d mV (%d ohms), %s",
                 posicao, mv_ldr, r_ldr, escuro ? "escuro" : "claro");
        vTaskDelay(pdMS_TO_TICKS(500));
    }
}
```

- A média de 16 leituras reduz o ruído do ADC, que oscila algumas dezenas de milivolts parado

- Os limites de `800` e `1200` mV são exemplos. Meça o valor do LDR com a luz que deve acender e apagar a lâmpada e ajuste

---

**Calibração e limites**

- A calibração por line fitting depende de valores gravados de fábrica no chip. Em placas sem esses valores, o `adc_cali_create_scheme_line_fitting` falha e o código precisa trabalhar com a leitura bruta (ver `../adc/calibration.md`)

- Com `ADC_ATTEN_DB_12`, a faixa útil vai até cerca de `3.1 V`, e perto das pontas a leitura perde precisão. O potenciômetro no fim do curso pode ler um pouco menos que o máximo

- A resistência do LDR calculada serve para comparar, e não como medida exata de luz

> O mesmo padrão vale para qualquer sensor analógico que entrega uma tensão, como sensores de umidade do solo, de gás e de corrente: ler em milivolts, fazer a média e converter pela fórmula do sensor
