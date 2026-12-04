**Servo motor**

> dispositivo externo — componente `esp_driver_ledc`

O servo é controlado por um canal do LEDC em `50 Hz`, onde a largura do pulso em microssegundos define o ângulo, e o código converte o ângulo pedido em duty, com limites de pulso ajustáveis por servo e um movimento suave em passos para evitar trancos e picos de corrente

> O sinal, a diferença entre o SG90 e o MG996R e a alimentação do servo estão em `doc/c/iot/hardware/actuators/servo.md`

---

**Ligação**

```text
fonte 5 V a 6 V (+) ──┬── vermelho do servo
                    [470uF]
fonte (-) ────────────┴── marrom do servo ── GND do ESP32
GPIO 18 ─────────────────── laranja do servo
```

---

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "driver/ledc.h"

#define PINO_SERVO GPIO_NUM_18
#define SERVO_RES LEDC_TIMER_14_BIT
#define SERVO_DUTY_MAX ((1 << 14) - 1)
#define SERVO_PERIODO_US 20000           // 50 Hz

// ajuste por servo: o pulso de 0 e de 180 graus
#define SERVO_MIN_US 500
#define SERVO_MAX_US 2500

static int angulo_atual = 90;

static uint32_t duty_do_pulso(uint32_t largura_us)
{
    return largura_us * SERVO_DUTY_MAX / SERVO_PERIODO_US;
}

static void servo_angulo(int graus)
{
    if (graus < 0) graus = 0;
    if (graus > 180) graus = 180;

    uint32_t largura = SERVO_MIN_US + (uint32_t)graus * (SERVO_MAX_US - SERVO_MIN_US) / 180;
    ledc_set_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, duty_do_pulso(largura));
    ledc_update_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0);
    angulo_atual = graus;
}

static void servo_iniciar(void)
{
    ledc_timer_config_t timer = {
        .speed_mode = LEDC_LOW_SPEED_MODE,
        .duty_resolution = SERVO_RES,
        .timer_num = LEDC_TIMER_0,
        .freq_hz = 50,
        .clk_cfg = LEDC_AUTO_CLK,
    };
    ESP_ERROR_CHECK(ledc_timer_config(&timer));

    ledc_channel_config_t canal = {
        .gpio_num = PINO_SERVO,
        .speed_mode = LEDC_LOW_SPEED_MODE,
        .channel = LEDC_CHANNEL_0,
        .timer_sel = LEDC_TIMER_0,
        .duty = 0,
    };
    ESP_ERROR_CHECK(ledc_channel_config(&canal));
    servo_angulo(angulo_atual);           // primeiro pulso já no ângulo inicial
}

// move de grau em grau, ms_por_grau controla a velocidade
static void servo_mover(int alvo, int ms_por_grau)
{
    while (angulo_atual != alvo) {
        servo_angulo(angulo_atual + (alvo > angulo_atual ? 1 : -1));
        vTaskDelay(pdMS_TO_TICKS(ms_por_grau));
    }
}

void app_main(void)
{
    servo_iniciar();

    while (1) {
        servo_mover(0, 10);              // cerca de 0.9 s de 90 até 0
        vTaskDelay(pdMS_TO_TICKS(500));
        servo_mover(180, 10);
        vTaskDelay(pdMS_TO_TICKS(500));
    }
}
```

- Com 14 bits em `50 Hz`, cada passo de duty vale cerca de `1.2 us`, precisão bem maior do que o servo consegue seguir

- O `servo_angulo` no fim do `servo_iniciar` faz o primeiro pulso já ser o ângulo inicial, sem passar por outro ângulo

---

**Ajustando os limites**

Cada servo tem a sua faixa real de pulso. Para achar os limites sem forçar o servo:

1. Comece com `SERVO_MIN_US` em `1000` e `SERVO_MAX_US` em `2000`

2. Diminua o mínimo de `50` em `50` até o servo parar de se mover na ponta, ou começar a zumbir

3. Volte `50` do ponto onde ele zumbiu, e repita para o máximo

> Um servo zumbindo parado em uma ponta está forçando contra o batente. Ele esquenta e puxa a corrente máxima, até `2.5 A` no MG996R

---

**Soltando o servo**

Parar os pulsos deixa o servo sem força e sem consumo, útil quando ele não precisa segurar a posição:

```c
ledc_stop(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, 0);   // pino em 0, sem pulsos
// para voltar a segurar, chame servo_angulo de novo
```

---

**Vários servos**

Todos os servos usam `50 Hz`, então dividem o mesmo timer, cada um com seu canal:

```c
ledc_channel_config_t canal_b = {
    .gpio_num = GPIO_NUM_19,
    .speed_mode = LEDC_LOW_SPEED_MODE,
    .channel = LEDC_CHANNEL_1,           // outro canal
    .timer_sel = LEDC_TIMER_0,           // mesmo timer de 50 Hz
    .duty = 0,
};
```

- O ESP32 tem 8 canais no modo de baixa velocidade e mais 8 no de alta velocidade, até 16 servos

- Com vários MG996R, a fonte precisa aguentar o pico de todos se movendo ao mesmo tempo. Mova um de cada vez quando a fonte for limitada

> Para o servo de rotação contínua, o mesmo código controla a velocidade: `90` graus é o pulso de parada, abaixo gira para um lado e acima para o outro
