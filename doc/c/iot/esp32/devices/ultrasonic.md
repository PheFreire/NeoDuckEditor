**Sensor ultrassônico**

> dispositivo externo — componentes `esp_driver_gpio` e `esp_timer`

O sensor ultrassônico HC-SR04 é lido com um pulso de `10 us` no TRIG e medindo a largura do pulso que volta no ECHO, e no ESP32 essa largura é medida com uma interrupção nas duas bordas do ECHO, guardando o tempo do `esp_timer_get_time` na subida e enviando a diferença para uma task na descida, sem travar a CPU durante a medição

> O funcionamento do sensor, a conta de distância e o divisor obrigatório no ECHO estão em `doc/c/iot/hardware/sensors/ultrasonic.md`

---

**Ligação**

```text
HC-SR04          ESP32
VCC ──────────── 5 V
GND ──────────── GND
TRIG ─────────── GPIO 13
ECHO ──[ 1k ]──┬─ GPIO 19
               │
            [ 2k ]
               │
              GND
```

---

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "freertos/queue.h"
#include "driver/gpio.h"
#include "esp_timer.h"
#include "esp_rom_sys.h"
#include "esp_log.h"

#define PINO_TRIG GPIO_NUM_13
#define PINO_ECHO GPIO_NUM_19
#define ECHO_MAX_US 23500                // cerca de 4 m

static const char *TAG = "distancia";
static QueueHandle_t fila_echo;
static int64_t subida_us;

static void IRAM_ATTR isr_echo(void *arg)
{
    int64_t agora = esp_timer_get_time();

    if (gpio_get_level(PINO_ECHO)) {
        subida_us = agora;               // subida: o som acabou de sair
    } else {
        int64_t largura = agora - subida_us;   // descida: o eco voltou
        BaseType_t acordou = pdFALSE;
        xQueueSendFromISR(fila_echo, &largura, &acordou);
        if (acordou) {
            portYIELD_FROM_ISR();
        }
    }
}

static void sensor_iniciar(void)
{
    fila_echo = xQueueCreate(1, sizeof(int64_t));

    gpio_config_t trig = {
        .pin_bit_mask = 1ULL << PINO_TRIG,
        .mode = GPIO_MODE_OUTPUT,
    };
    ESP_ERROR_CHECK(gpio_config(&trig));
    gpio_set_level(PINO_TRIG, 0);

    gpio_config_t echo = {
        .pin_bit_mask = 1ULL << PINO_ECHO,
        .mode = GPIO_MODE_INPUT,
        .intr_type = GPIO_INTR_ANYEDGE,  // subida e descida
    };
    ESP_ERROR_CHECK(gpio_config(&echo));

    ESP_ERROR_CHECK(gpio_install_isr_service(0));
    ESP_ERROR_CHECK(gpio_isr_handler_add(PINO_ECHO, isr_echo, NULL));
}

// devolve a distância em cm, ou -1 se nada voltou dentro do alcance
static float sensor_medir_cm(void)
{
    xQueueReset(fila_echo);              // descarta uma medição antiga

    gpio_set_level(PINO_TRIG, 1);
    esp_rom_delay_us(10);
    gpio_set_level(PINO_TRIG, 0);

    int64_t largura;
    if (xQueueReceive(fila_echo, &largura, pdMS_TO_TICKS(60)) != pdTRUE) {
        return -1;                       // o ECHO nem subiu nem desceu
    }
    if (largura > ECHO_MAX_US) {
        return -1;                       // fora de alcance
    }
    return largura / 58.0f;
}

void app_main(void)
{
    sensor_iniciar();

    while (1) {
        float cm = sensor_medir_cm();
        if (cm < 0) {
            ESP_LOGW(TAG, "fora de alcance");
        } else {
            ESP_LOGI(TAG, "%.1f cm", cm);
        }
        vTaskDelay(pdMS_TO_TICKS(100));  // pelo menos 60 ms entre medições
    }
}
```

- O `esp_timer_get_time` devolve microssegundos desde o boot e pode ser chamado dentro da ISR

- A fila de tamanho `1` com `xQueueReset` antes de cada medição garante que a task lê a largura da medição atual, e não de uma anterior

- O tempo limite de `60 ms` cobre o caso de o sensor estar desconectado, quando nenhuma borda chega

---

**Filtrando leituras**

Uma leitura isolada pode vir errada, por um eco de outra superfície ou por ruído. A mediana de algumas leituras descarta os valores fora da curva:

```c
static float sensor_mediana_cm(void)
{
    float v[5];
    for (int i = 0; i < 5; i++) {
        v[i] = sensor_medir_cm();
        vTaskDelay(pdMS_TO_TICKS(60));
    }
    // ordenação simples de 5 valores
    for (int i = 0; i < 4; i++) {
        for (int j = i + 1; j < 5; j++) {
            if (v[j] < v[i]) { float t = v[i]; v[i] = v[j]; v[j] = t; }
        }
    }
    return v[2];                         // o valor do meio
}
```

> Leituras de `-1` entram na ordenação como os menores valores. Com mais de duas leituras fora de alcance, a mediana também sai `-1`, o que é o resultado esperado

---

**Corrigindo pela temperatura**

Com a temperatura do ar vinda de um DHT ou outro sensor, a velocidade do som é corrigida na conta:

```c
float velocidade_cm_us = (331.3f + 0.606f * temperatura) / 10000.0f;
float cm = largura * velocidade_cm_us / 2.0f;
```
