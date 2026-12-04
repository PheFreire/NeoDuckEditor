**Motor DC com ponte H**

> dispositivo externo — componentes `esp_driver_gpio` e `esp_driver_ledc`

Um motor DC ligado a uma ponte H, como o L298N ou o TB6612FNG, é controlado por dois GPIOs que escolhem o sentido e por um canal do LEDC no pino de habilitação que define a velocidade, e o código junta tudo em uma função que recebe a velocidade de `-100` a `100`, com o sinal indicando o sentido

> A tabela de IN1, IN2 e EN, os módulos comuns e a alimentação do motor estão em `doc/c/iot/hardware/actuators/h-bridge.md`

---

**Ligação com o L298N**

```text
L298N            ESP32 e fonte
IN1 ──────────── GPIO 26
IN2 ──────────── GPIO 27
ENA ──────────── GPIO 13  (jumper do ENA removido)
12V ──────────── fonte do motor (+)
GND ──────────── fonte do motor (-) e GND do ESP32
OUT1, OUT2 ───── motor
```

---

```c
#include <stdlib.h>
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "driver/gpio.h"
#include "driver/ledc.h"

#define PINO_IN1 GPIO_NUM_26
#define PINO_IN2 GPIO_NUM_27
#define PINO_ENA GPIO_NUM_13
#define DUTY_MAX 1023                    // LEDC de 10 bits

static void motor_iniciar(void)
{
    gpio_config_t cfg = {
        .pin_bit_mask = (1ULL << PINO_IN1) | (1ULL << PINO_IN2),
        .mode = GPIO_MODE_OUTPUT,
    };
    ESP_ERROR_CHECK(gpio_config(&cfg));
    gpio_set_level(PINO_IN1, 0);
    gpio_set_level(PINO_IN2, 0);

    ledc_timer_config_t timer = {
        .speed_mode = LEDC_LOW_SPEED_MODE,
        .duty_resolution = LEDC_TIMER_10_BIT,
        .timer_num = LEDC_TIMER_0,
        .freq_hz = 20000,
        .clk_cfg = LEDC_AUTO_CLK,
    };
    ESP_ERROR_CHECK(ledc_timer_config(&timer));

    ledc_channel_config_t canal = {
        .gpio_num = PINO_ENA,
        .speed_mode = LEDC_LOW_SPEED_MODE,
        .channel = LEDC_CHANNEL_0,
        .timer_sel = LEDC_TIMER_0,
        .duty = 0,
    };
    ESP_ERROR_CHECK(ledc_channel_config(&canal));
}

// velocidade de -100 (ré total) a 100 (frente total), 0 para
static void motor_velocidade(int velocidade)
{
    if (velocidade > 100) velocidade = 100;
    if (velocidade < -100) velocidade = -100;

    gpio_set_level(PINO_IN1, velocidade > 0);
    gpio_set_level(PINO_IN2, velocidade < 0);

    uint32_t duty = (uint32_t)abs(velocidade) * DUTY_MAX / 100;
    ledc_set_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, duty);
    ledc_update_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0);
}

static void motor_freiar(void)
{
    gpio_set_level(PINO_IN1, 1);         // IN1 e IN2 em 1: terminais em curto, para rápido
    gpio_set_level(PINO_IN2, 1);
    ledc_set_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, DUTY_MAX);
    ledc_update_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0);
}

void app_main(void)
{
    motor_iniciar();

    while (1) {
        motor_velocidade(60);            // frente a 60%
        vTaskDelay(pdMS_TO_TICKS(2000));
        motor_freiar();
        vTaskDelay(pdMS_TO_TICKS(500));
        motor_velocidade(-60);           // ré a 60%
        vTaskDelay(pdMS_TO_TICKS(2000));
        motor_velocidade(0);             // solto, para por inércia
        vTaskDelay(pdMS_TO_TICKS(1000));
    }
}
```

- Com velocidade `0`, os dois IN ficam em `0` e o motor fica solto

- Se o motor girar ao contrário do esperado, troque os fios em `OUT1` e `OUT2`, ou troque `PINO_IN1` com `PINO_IN2` no código

---

**Rampa**

Mudar a velocidade aos poucos reduz os picos de corrente que reiniciam o ESP32 e protege as engrenagens:

```c
static int velocidade_atual = 0;

static void motor_ir_para(int alvo, int passo_ms)
{
    while (velocidade_atual != alvo) {
        velocidade_atual += (alvo > velocidade_atual) ? 1 : -1;
        motor_velocidade(velocidade_atual);
        vTaskDelay(pdMS_TO_TICKS(passo_ms));
    }
}

motor_ir_para(100, 10);    // de 0 a 100 em cerca de 1 s
motor_ir_para(-100, 10);   // passa por 0 antes de inverter
```

> Com o tick padrão de `10 ms`, um `passo_ms` menor que `10` vira zero ticks e a rampa acontece de uma vez. Use `10` ou mais

---

**DRV8833 e L9110S**

Esses módulos não têm pino EN. O PWM vai em uma das entradas e a outra fica em `0`:

| Sentido | IN1 | IN2 |
|---------|-----|-----|
| frente | PWM | `0` |
| ré | `0` | PWM |
| solto | `0` | `0` |

- São dois canais de LEDC por motor, um em cada entrada, e o código zera um canal antes de usar o outro

> Para dois motores, como em um robô com duas rodas, repita os pinos e use um segundo canal de LEDC no mesmo timer
