**Carga com MOSFET ou TIP120**

> dispositivo externo — componentes `esp_driver_ledc` e `esp_adc`

Uma carga de corrente alta, como um motor DC de um sentido só, uma fita de LED ou uma ventoinha, é controlada por um MOSFET ou um TIP120 com o gate ou a base ligada a um canal do LEDC, e o duty do PWM define a potência entregue à carga, neste exemplo ajustada por um potenciômetro lido no ADC

> A escolha do MOSFET de nível lógico, o resistor de gate e o diodo flyback estão em `doc/c/iot/hardware/switching/mosfet.md` e `doc/c/iot/hardware/switching/transistor.md`

---

**Ligação**

```text
fonte 12 V (+) ──┬──────────── carga (+)
                 │
           diodo flyback       só para motores e bobinas
                 │
carga (-) ───────┴──── drain do MOSFET
GPIO 25 ──[ 220 ]───── gate,  com 10k do gate para o GND
GND da fonte ───────── source ── GND do ESP32

potenciômetro: pontas em 3.3 V e GND, cursor no GPIO 34
```

- Com TIP120, troque o resistor de `220` por um de `680` a `1k` na base

---

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "driver/ledc.h"
#include "esp_adc/adc_oneshot.h"
#include "esp_log.h"

#define PINO_CARGA GPIO_NUM_25
#define CANAL_POT ADC_CHANNEL_6         // GPIO 34
#define RES_PWM LEDC_TIMER_10_BIT       // duty de 0 a 1023
#define DUTY_MAX 1023

static const char *TAG = "carga";

static void pwm_iniciar(void)
{
    ledc_timer_config_t timer = {
        .speed_mode = LEDC_LOW_SPEED_MODE,
        .duty_resolution = RES_PWM,
        .timer_num = LEDC_TIMER_0,
        .freq_hz = 20000,               // 20 kHz, fora da audição
        .clk_cfg = LEDC_AUTO_CLK,
    };
    ESP_ERROR_CHECK(ledc_timer_config(&timer));

    ledc_channel_config_t canal = {
        .gpio_num = PINO_CARGA,
        .speed_mode = LEDC_LOW_SPEED_MODE,
        .channel = LEDC_CHANNEL_0,
        .timer_sel = LEDC_TIMER_0,
        .duty = 0,                      // começa desligado
    };
    ESP_ERROR_CHECK(ledc_channel_config(&canal));
}

static void carga_definir(uint32_t duty)
{
    ledc_set_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, duty);
    ledc_update_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0);
}

void app_main(void)
{
    pwm_iniciar();

    adc_oneshot_unit_handle_t adc;
    adc_oneshot_unit_init_cfg_t cfg_unidade = { .unit_id = ADC_UNIT_1 };
    ESP_ERROR_CHECK(adc_oneshot_new_unit(&cfg_unidade, &adc));

    adc_oneshot_chan_cfg_t cfg_canal = {
        .atten = ADC_ATTEN_DB_12,
        .bitwidth = ADC_BITWIDTH_DEFAULT,
    };
    ESP_ERROR_CHECK(adc_oneshot_config_channel(adc, CANAL_POT, &cfg_canal));

    uint32_t duty_atual = 0;

    while (1) {
        int bruto;
        ESP_ERROR_CHECK(adc_oneshot_read(adc, CANAL_POT, &bruto));

        uint32_t duty = (uint32_t)bruto * DUTY_MAX / 4095;   // 0 a 4095 vira 0 a 1023
        if (duty < 30) {
            duty = 0;                     // zona morta: o pot no fim desliga de vez
        }

        if (duty > duty_atual + 8 || duty + 8 < duty_atual) {   // ignora o ruído do ADC
            duty_atual = duty;
            carga_definir(duty_atual);
            ESP_LOGI(TAG, "potência %lu%%", duty_atual * 100 / DUTY_MAX);
        }

        vTaskDelay(pdMS_TO_TICKS(50));
    }
}
```

- O LEDC em `20 kHz` com 10 bits fica dentro do limite do clock de `80 MHz`, que permite até 11 bits nessa frequência

- A zona morta no começo evita que o motor fique zumbindo com um duty baixo demais para girar

- A diferença mínima de `8` ignora a oscilação natural da leitura do ADC e evita mudanças constantes no PWM

---

**Partida suave**

Um motor ligado direto em 100% puxa o maior pico de corrente. O fade do LEDC sobe o duty aos poucos por hardware:

```c
ledc_fade_func_install(0);   // uma vez, no início

ledc_set_fade_with_time(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, DUTY_MAX, 1500);   // 1.5 s até o máximo
ledc_fade_start(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, LEDC_FADE_NO_WAIT);
```

> Depois do `ledc_fade_func_install`, use o fade ou o par `ledc_set_duty` e `ledc_update_duty`, mas não os dois ao mesmo tempo no mesmo canal enquanto um fade está em andamento (ver `../ledc/fade.md`)

---

**Ventoinha e fita de LED**

| Carga | Frequência | Observação |
|-------|------------|------------|
| motor DC, bomba | `20 kHz` | silencioso, com diodo flyback |
| fita de LED | `1 kHz` a `5 kHz` | sem cintilação em câmeras, sem diodo |
| ventoinha de 2 fios | `20 kHz` a `25 kHz` | abaixo de 30% pode não girar |
| ventoinha de 4 fios (PWM) | `25 kHz` no fio de controle | o MOSFET não é necessário, o PWM vai direto no fio azul |
