**Motor de passo com A4988**

> dispositivo externo — componentes `esp_driver_gpio` e `esp_driver_rmt`

O motor de passo com o driver A4988 é controlado por um pino de DIR que define o sentido e por pulsos no pino STEP, um por passo, e no ESP32 esses pulsos podem vir de um loop simples com espera, bom para testar a ligação, ou do periférico RMT, que gera a sequência inteira com rampa de aceleração sem ocupar a CPU

> O NEMA 17, a ligação das bobinas, o microstepping e o ajuste de corrente pelo Vref estão em `doc/c/iot/hardware/actuators/stepper-motor.md` e `doc/c/iot/hardware/actuators/a4988.md`. Ajuste o Vref antes de rodar qualquer código

---

**Ligação**

```text
A4988            ESP32 e fonte
VMOT ─────────── fonte 12 V (+), com 100 uF para o GND
GND (motor) ──── fonte 12 V (-)
VDD ──────────── 3.3 V
GND (lógica) ─── GND do ESP32
STEP ─────────── GPIO 32
DIR ──────────── GPIO 33
EN ───────────── GPIO 14
RST ──────────── SLP  (jumper entre os dois)
MS1, MS2, MS3 ── soltos, passo inteiro
1A, 1B ───────── bobina A do motor
2A, 2B ───────── bobina B do motor
```

---

**Testando a ligação**

Um loop com pulsos lentos confirma a ligação antes de partir para o RMT:

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "driver/gpio.h"
#include "esp_rom_sys.h"

#define PINO_STEP GPIO_NUM_32
#define PINO_DIR GPIO_NUM_33
#define PINO_EN GPIO_NUM_14

void app_main(void)
{
    gpio_config_t cfg = {
        .pin_bit_mask = (1ULL << PINO_STEP) | (1ULL << PINO_DIR) | (1ULL << PINO_EN),
        .mode = GPIO_MODE_OUTPUT,
    };
    ESP_ERROR_CHECK(gpio_config(&cfg));
    gpio_set_level(PINO_EN, 0);          // EN ativo em nível baixo: driver ligado

    while (1) {
        gpio_set_level(PINO_DIR, 1);
        for (int i = 0; i < 200; i++) {  // 200 passos, uma volta em passo inteiro
            gpio_set_level(PINO_STEP, 1);
            esp_rom_delay_us(10);
            gpio_set_level(PINO_STEP, 0);
            vTaskDelay(1);               // um tick, 10 ms: 100 passos por segundo
        }
        vTaskDelay(pdMS_TO_TICKS(1000));
        gpio_set_level(PINO_DIR, 0);     // inverte o sentido na próxima volta
    }
}
```

- 100 passos por segundo é lento, mas funciona sem rampa e confirma que as bobinas estão nos pares certos

- O `vTaskDelay(1)` libera a CPU entre os passos. Um loop só com `esp_rom_delay_us` ocupa a CPU inteira e dispara o watchdog

> Se o motor só treme sem girar, os fios de bobinas diferentes estão misturados. Se gira para o lado errado, troque os dois fios de uma das bobinas ou inverta o DIR no código

---

**Movimento com rampa pelo RMT**

Para velocidades altas, o motor precisa acelerar aos poucos. O código monta um array com um símbolo por passo, cada um com seu período, e o RMT gera os pulsos:

```c
#include "driver/rmt_tx.h"
#include "driver/rmt_encoder.h"

#define MAX_PASSOS 3200                  // 12.8 KB de símbolos
#define PERIODO_INICIAL_US 2000          // 500 passos por segundo na partida
#define PERIODO_FINAL_US 400             // 2500 passos por segundo na velocidade de cruzeiro
#define PASSOS_RAMPA 300

static rmt_channel_handle_t canal_step;
static rmt_encoder_handle_t copia;
static rmt_symbol_word_t passos[MAX_PASSOS];   // static: precisa existir durante a transmissão

static void motor_iniciar(void)
{
    rmt_tx_channel_config_t cfg = {
        .gpio_num = PINO_STEP,
        .clk_src = RMT_CLK_SRC_DEFAULT,
        .resolution_hz = 1000000,        // 1 tick = 1 us
        .mem_block_symbols = 64,
        .trans_queue_depth = 4,
    };
    ESP_ERROR_CHECK(rmt_new_tx_channel(&cfg, &canal_step));

    rmt_copy_encoder_config_t cfg_copia = {};
    ESP_ERROR_CHECK(rmt_new_copy_encoder(&cfg_copia, &copia));
    ESP_ERROR_CHECK(rmt_enable(canal_step));

    gpio_config_t cfg_gpio = {
        .pin_bit_mask = (1ULL << PINO_DIR) | (1ULL << PINO_EN),
        .mode = GPIO_MODE_OUTPUT,
    };
    ESP_ERROR_CHECK(gpio_config(&cfg_gpio));
    gpio_set_level(PINO_EN, 0);
}

static uint32_t periodo_do_passo(int i, int total)
{
    int rampa = PASSOS_RAMPA;
    if (rampa > total / 2) {
        rampa = total / 2;               // movimento curto: acelera até a metade e desacelera
    }

    int distancia_da_ponta = i < total - 1 - i ? i : total - 1 - i;
    if (distancia_da_ponta >= rampa) {
        return PERIODO_FINAL_US;         // trecho de velocidade constante
    }
    // interpolação linear entre o período inicial e o final
    return PERIODO_INICIAL_US - (PERIODO_INICIAL_US - PERIODO_FINAL_US) * distancia_da_ponta / rampa;
}

// passos positivos giram para um lado, negativos para o outro
static void motor_mover(int quantidade)
{
    int total = quantidade < 0 ? -quantidade : quantidade;
    if (total == 0) return;
    if (total > MAX_PASSOS) total = MAX_PASSOS;

    gpio_set_level(PINO_DIR, quantidade > 0);
    esp_rom_delay_us(5);                 // DIR estável antes do primeiro pulso

    for (int i = 0; i < total; i++) {
        uint32_t periodo = periodo_do_passo(i, total);
        passos[i] = (rmt_symbol_word_t){
            .level0 = 1, .duration0 = 10,              // STEP em alto por 10 us
            .level1 = 0, .duration1 = periodo - 10,    // resto do período em baixo
        };
    }

    rmt_transmit_config_t cfg_tx = { .loop_count = 0 };
    ESP_ERROR_CHECK(rmt_transmit(canal_step, copia, passos, total * sizeof(rmt_symbol_word_t), &cfg_tx));
    ESP_ERROR_CHECK(rmt_tx_wait_all_done(canal_step, -1));   // espera o movimento acabar
}

void app_main(void)
{
    motor_iniciar();

    while (1) {
        motor_mover(2000);               // 10 voltas em passo inteiro
        vTaskDelay(pdMS_TO_TICKS(500));
        motor_mover(-2000);              // volta para o início
        vTaskDelay(pdMS_TO_TICKS(500));
    }
}
```

- Enquanto o RMT gera os pulsos, a task fica parada no `rmt_tx_wait_all_done` sem ocupar a CPU. Outras tasks rodam normalmente

- A rampa linear no período é simples e funciona bem até velocidades médias. Rampas de aceleração constante, usadas em impressoras 3D, calculam o período com raiz quadrada

- Os limites de velocidade dependem do motor, da tensão da fonte, da corrente e da carga. Aumente o `PERIODO_FINAL_US` se o motor perder passos

---

**Posição**

O motor não informa onde está. O programa guarda a posição contando os passos enviados:

```c
static int32_t posicao = 0;

static void motor_ir_para(int32_t alvo)
{
    motor_mover(alvo - posicao);
    posicao = alvo;
}
```

- Ao ligar, a posição real é desconhecida. Um fim de curso lido como botão permite levar o motor até ele e zerar a `posicao`

- Se o motor perder passos, a `posicao` deixa de ser a real até o próximo homing

---

**Desligando entre movimentos**

```c
gpio_set_level(PINO_EN, 1);   // bobinas sem corrente: motor solto e frio
gpio_set_level(PINO_EN, 0);   // liga antes do próximo movimento
vTaskDelay(pdMS_TO_TICKS(10));
```

> Com o driver desligado, o eixo gira livre com qualquer força. Se o mecanismo pode cair ou se mover pelo próprio peso, como um eixo vertical, mantenha o driver ligado
