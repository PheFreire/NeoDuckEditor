**PWM**

> `driver/ledc.h` — componente `esp_driver_ledc`

O PWM (Pulse Width Modulation) é um sinal digital que alterna entre `0` e `1` em uma frequência fixa, onde a fração do tempo em que ele fica em `1`, chamada de duty cycle, controla a potência média entregue, fazendo um LED parecer mais fraco ou um motor girar mais devagar sem precisar de uma tensão analógica

---

```text
duty 25%    ‾|___|‾|___|‾|___|      média de 0.8 V
duty 50%    ‾‾|__|‾‾|__|‾‾|__|      média de 1.65 V
duty 75%    ‾‾‾|_|‾‾‾|_|‾‾‾|_|      média de 2.5 V
            └─┘
           período = 1 / frequência
```

---

**Duty e resolução**

O duty é um inteiro de `0` até `2^bits - 1`, onde `bits` é a resolução escolhida no timer:

| Resolução | Duty máximo | 50% |
|-----------|-------------|-----|
| `LEDC_TIMER_8_BIT` | `255` | `128` |
| `LEDC_TIMER_10_BIT` | `1023` | `512` |
| `LEDC_TIMER_13_BIT` | `8191` | `4096` |
| `LEDC_TIMER_14_BIT` | `16383` | `8192` |

```c
#define RESOLUCAO_BITS 13
#define DUTY_MAX ((1 << RESOLUCAO_BITS) - 1)

uint32_t duty_de_porcentagem(int porcentagem)
{
    return (uint32_t)porcentagem * DUTY_MAX / 100;
}
```

---

**Frequência e resolução juntas**

O LEDC conta pulsos de um clock de 80 MHz. Quanto maior a resolução, menor a frequência máxima:

```text
frequência máxima = 80 000 000 / 2^bits
```

| Resolução | Frequência máxima |
|-----------|-------------------|
| 8 bits | 312 kHz |
| 10 bits | 78 kHz |
| 13 bits | 9.7 kHz |
| 14 bits | 4.8 kHz |

- Uma combinação impossível faz o `ledc_timer_config` falhar com `requested frequency and duty resolution can not be achieved`

| Uso | Frequência | Resolução |
|-----|------------|-----------|
| brilho de LED | de 1 a 5 kHz | 13 bits |
| motor DC com driver | de 1 a 20 kHz | 10 bits |
| servo | 50 Hz | 14 bits |
| buzzer, tons | a frequência da nota | 10 bits, duty em 50% |

---

**Servo**

Um servo comum lê um pulso a cada 20 ms (50 Hz) e a largura do pulso, de 1 ms a 2 ms, define o ângulo de 0 a 180 graus:

```c
#define SERVO_RES_BITS 14
#define SERVO_PERIODO_US 20000

static uint32_t duty_do_angulo(int graus)
{
    int largura_us = 1000 + graus * 1000 / 180;   // de 1000 a 2000 us
    return (uint32_t)largura_us * ((1 << SERVO_RES_BITS) - 1) / SERVO_PERIODO_US;
}

ledc_timer_config_t timer = {
    .speed_mode = LEDC_LOW_SPEED_MODE,
    .duty_resolution = LEDC_TIMER_14_BIT,
    .timer_num = LEDC_TIMER_1,
    .freq_hz = 50,
    .clk_cfg = LEDC_AUTO_CLK,
};
ledc_timer_config(&timer);

ledc_channel_config_t canal = {
    .gpio_num = GPIO_NUM_18,
    .speed_mode = LEDC_LOW_SPEED_MODE,
    .channel = LEDC_CHANNEL_3,
    .timer_sel = LEDC_TIMER_1,
    .duty = duty_do_angulo(90),   // começa no meio
};
ledc_channel_config(&canal);

ledc_set_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_3, duty_do_angulo(0));
ledc_update_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_3);
```

> Os limites de 1 ms e 2 ms variam de um servo para outro. Muitos aceitam de 0.5 ms a 2.5 ms. Teste aos poucos, porque forçar além do limite mecânico esquenta e estraga o servo
