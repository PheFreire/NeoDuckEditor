**PIR e sensor IR de obstáculo**

> dispositivo externo — componente `esp_driver_gpio`

O sensor de movimento PIR e o sensor IR de obstáculo entregam uma saída digital pronta, e no ESP32 os dois são lidos como botões: pinos de entrada com interrupção nas mudanças de nível, que avisam uma task por uma fila, com o cuidado de ignorar o PIR durante o aquecimento e de tratar o IR de obstáculo como ativo em nível baixo

> O funcionamento e os ajustes de cada sensor estão em `doc/c/iot/hardware/sensors/pir.md` e `doc/c/iot/hardware/sensors/ir-obstacle.md`

---

**Ligação**

```text
PIR HC-SR501       ESP32
VCC ────────────── 5 V
OUT ────────────── GPIO 26   (saída de 3.3 V, liga direto)
GND ────────────── GND

IR de obstáculo    ESP32
VCC ────────────── 3.3 V
OUT ────────────── GPIO 27
GND ────────────── GND
```

---

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "freertos/queue.h"
#include "driver/gpio.h"
#include "esp_timer.h"
#include "esp_log.h"

#define PINO_PIR GPIO_NUM_26
#define PINO_OBSTACULO GPIO_NUM_27
#define PIR_AQUECIMENTO_US (60 * 1000000LL)   // 60 s

static const char *TAG = "sensores";
static QueueHandle_t fila_eventos;

typedef struct {
    gpio_num_t pino;
    int nivel;
} Evento;

static void IRAM_ATTR isr_sensor(void *arg)
{
    Evento e = {
        .pino = (gpio_num_t)(uint32_t)arg,
        .nivel = gpio_get_level((gpio_num_t)(uint32_t)arg),
    };
    xQueueSendFromISR(fila_eventos, &e, NULL);
}

static void tarefa_sensores(void *arg)
{
    Evento e;
    while (1) {
        xQueueReceive(fila_eventos, &e, portMAX_DELAY);

        if (e.pino == PINO_PIR) {
            if (esp_timer_get_time() < PIR_AQUECIMENTO_US) {
                continue;                // ainda aquecendo, a saída não é confiável
            }
            ESP_LOGI(TAG, "%s", e.nivel ? "movimento detectado" : "sem movimento");
        } else if (e.pino == PINO_OBSTACULO) {
            ESP_LOGI(TAG, "%s", e.nivel == 0 ? "obstáculo à frente" : "caminho livre");   // ativo em baixo
        }
    }
}

void app_main(void)
{
    fila_eventos = xQueueCreate(16, sizeof(Evento));

    gpio_config_t cfg = {
        .pin_bit_mask = (1ULL << PINO_PIR) | (1ULL << PINO_OBSTACULO),
        .mode = GPIO_MODE_INPUT,
        .intr_type = GPIO_INTR_ANYEDGE,
    };
    ESP_ERROR_CHECK(gpio_config(&cfg));

    ESP_ERROR_CHECK(gpio_install_isr_service(0));
    ESP_ERROR_CHECK(gpio_isr_handler_add(PINO_PIR, isr_sensor, (void *)PINO_PIR));
    ESP_ERROR_CHECK(gpio_isr_handler_add(PINO_OBSTACULO, isr_sensor, (void *)PINO_OBSTACULO));

    xTaskCreate(tarefa_sensores, "sensores", 3072, NULL, 5, NULL);
    ESP_LOGI(TAG, "aguardando o PIR aquecer por 60 s");
}
```

- O nível é lido dentro da ISR, no instante da borda. Lido depois, na task, ele já poderia ter mudado de novo

- O `arg` de cada handler carrega o número do pino, e a mesma ISR atende os dois sensores

- Os dois módulos têm saída ativa, sem precisar de pull-up. O IR de obstáculo tem pull-up na própria placa

---

**Luz por presença**

O uso clássico do PIR é manter uma luz acesa enquanto houver movimento e apagar depois de um tempo sem nenhum:

```c
#define TEMPO_ACESA_US (120 * 1000000LL)   // 2 minutos sem movimento

static int64_t ultimo_movimento_us = 0;

// na tarefa, a cada evento de movimento
ultimo_movimento_us = esp_timer_get_time();
rele_definir(true);

// em um loop periódico, a cada segundo
if (esp_timer_get_time() - ultimo_movimento_us > TEMPO_ACESA_US) {
    rele_definir(false);
}
```

- Com o trimpot de tempo do PIR no mínimo e o jumper em `H`, cada movimento gera uma subida e o código decide o tempo, sem depender do ajuste do módulo

---

**Ruído no IR de obstáculo**

Perto do limite de detecção, a saída do IR de obstáculo oscila várias vezes em poucos milissegundos, como o bounce de um botão:

- Ignore mudanças que chegam menos de `50 ms` depois da anterior, guardando o tempo do último evento aceito

- Ou leia o pino na task em intervalos fixos, como a cada `20 ms`, e só aceite a mudança depois de duas leituras iguais

> Com muitos sensores, a mesma ISR e a mesma fila atendem todos. Basta acrescentar o pino na máscara do `gpio_config` e um `gpio_isr_handler_add` para cada um (ver `../gpio/interrupts.md`)
