**ledc**

> `driver/ledc.h` — componente `esp_driver_ledc`

O LEDC (LED Control) é o periférico de PWM do ESP32, que gera sinais digitais repetitivos com frequência e largura de pulso controladas pelo hardware, sem ocupar a CPU, usados para controlar o brilho de LEDs, a velocidade de motores, a posição de servos e para gerar tons em buzzers

```c
#include "driver/ledc.h"

void app_main(void)
{
    ledc_timer_config_t timer = {
        .speed_mode = LEDC_LOW_SPEED_MODE,
        .duty_resolution = LEDC_TIMER_13_BIT,   // duty de 0 a 8191
        .timer_num = LEDC_TIMER_0,
        .freq_hz = 5000,                        // 5 kHz
        .clk_cfg = LEDC_AUTO_CLK,
    };
    ESP_ERROR_CHECK(ledc_timer_config(&timer));

    ledc_channel_config_t canal = {
        .gpio_num = GPIO_NUM_2,
        .speed_mode = LEDC_LOW_SPEED_MODE,
        .channel = LEDC_CHANNEL_0,
        .timer_sel = LEDC_TIMER_0,
        .duty = 0,
    };
    ESP_ERROR_CHECK(ledc_channel_config(&canal));

    ledc_set_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, 4096);   // 50% do brilho
    ledc_update_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0);
}
```

---

**Conteúdo**

| Assunto | O que cobre | Ver |
|---------|-------------|-----|
| PWM | frequência, duty, resolução, servos e motores | `pwm.md` |
| fade | variar o duty suavemente pelo hardware | `fade.md` |

- Cada função tem sua nota em `functions/`

---

**Timers e canais**

```text
timer 0 (5 kHz, 13 bits) ──┬── canal 0  →  GPIO 2   (LED vermelho)
                           ├── canal 1  →  GPIO 4   (LED verde)
                           └── canal 2  →  GPIO 5   (LED azul)

timer 1 (50 Hz, 14 bits) ──── canal 3  →  GPIO 18  (servo)
```

- O **timer** define a frequência e a resolução. Cada modo tem 4 timers

- O **canal** liga um timer a um pino e tem o seu próprio duty. Cada modo tem 8 canais

- Vários canais podem usar o mesmo timer, com a mesma frequência e duties diferentes

- O ESP32 clássico tem dois modos, `LEDC_HIGH_SPEED_MODE` e `LEDC_LOW_SPEED_MODE`, totalizando 16 canais. Os outros chips só têm o `LEDC_LOW_SPEED_MODE`, então use ele para o código funcionar em todos

| Função | O que faz | Ver |
|--------|-----------|-----|
| `ledc_timer_config` | configura frequência e resolução de um timer | `functions/ledc_timer_config.md` |
| `ledc_channel_config` | liga um canal a um pino e a um timer | `functions/ledc_channel_config.md` |
| `ledc_set_duty` | define o novo duty de um canal | `functions/ledc_set_duty.md` |
| `ledc_update_duty` | aplica o duty definido | `functions/ledc_update_duty.md` |
| `ledc_set_freq` | muda a frequência de um timer | `functions/ledc_set_freq.md` |
| `ledc_stop` | para o sinal e deixa o pino em um nível fixo | `functions/ledc_stop.md` |
| `ledc_fade_func_install` | prepara o fade por hardware | `functions/ledc_fade_func_install.md` |
| `ledc_set_fade_with_time` | define um fade até um duty em um tempo | `functions/ledc_set_fade_with_time.md` |
| `ledc_fade_start` | começa o fade definido | `functions/ledc_fade_start.md` |
