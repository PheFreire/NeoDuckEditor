**Sensor DHT11 e DHT22**

> dispositivo externo — componentes `esp_driver_gpio` e `esp_driver_rmt`

O DHT11 e o DHT22 são lidos no ESP32 combinando o GPIO e o RMT no mesmo pino: o GPIO em modo open drain gera o sinal de início puxando o fio para baixo, e um canal de RX do RMT grava a resposta do sensor com a duração de cada pulso, que o código transforma nos 40 bits de umidade, temperatura e checksum

> O protocolo, a diferença entre os modelos e o formato dos 40 bits estão em `doc/c/iot/hardware/sensors/dht.md`

---

**Ligação**

```text
módulo DHT       ESP32
VCC ──────────── 3.3 V
DATA ─────────── GPIO 4   (o módulo já tem o pull-up de 10k)
GND ──────────── GND
```

---

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "freertos/queue.h"
#include "driver/gpio.h"
#include "driver/rmt_rx.h"
#include "esp_rom_sys.h"
#include "esp_log.h"

#define PINO_DHT GPIO_NUM_4
#define DHT22 1                          // 0 para o DHT11

static const char *TAG = "dht";
static rmt_channel_handle_t canal_rx;
static QueueHandle_t fila_rx;

static bool ao_receber(rmt_channel_handle_t canal, const rmt_rx_done_event_data_t *dados, void *ctx)
{
    BaseType_t acordou = pdFALSE;
    xQueueSendFromISR(fila_rx, dados, &acordou);
    return acordou == pdTRUE;
}

static void dht_iniciar(void)
{
    rmt_rx_channel_config_t cfg = {
        .gpio_num = PINO_DHT,
        .clk_src = RMT_CLK_SRC_DEFAULT,
        .resolution_hz = 1000000,        // 1 tick = 1 us
        .mem_block_symbols = 64,
    };
    ESP_ERROR_CHECK(rmt_new_rx_channel(&cfg, &canal_rx));

    fila_rx = xQueueCreate(1, sizeof(rmt_rx_done_event_data_t));
    rmt_rx_event_callbacks_t cbs = { .on_recv_done = ao_receber };
    ESP_ERROR_CHECK(rmt_rx_register_event_callbacks(canal_rx, &cbs, NULL));
    ESP_ERROR_CHECK(rmt_enable(canal_rx));

    // depois do RMT: o mesmo pino também vira saída open drain, para o sinal de início
    gpio_set_direction(PINO_DHT, GPIO_MODE_INPUT_OUTPUT_OD);
    gpio_set_level(PINO_DHT, 1);         // 1 em open drain = fio solto
}

static esp_err_t dht_ler(float *umidade, float *temperatura)
{
    static rmt_symbol_word_t simbolos[64];
    rmt_receive_config_t cfg = {
        .signal_range_min_ns = 1000,     // ignora pulsos menores que 1 us
        .signal_range_max_ns = 200000,   // 200 us sem mudança: o sensor terminou
    };

    // sinal de início
    gpio_set_level(PINO_DHT, 0);
#if DHT22
    esp_rom_delay_us(1200);              // DHT22: pouco mais de 1 ms
#else
    vTaskDelay(pdMS_TO_TICKS(30));       // DHT11: pelo menos 18 ms, 30 ms garante 2 ticks inteiros
#endif

    ESP_ERROR_CHECK(rmt_receive(canal_rx, simbolos, sizeof(simbolos), &cfg));   // arma antes de soltar
    gpio_set_level(PINO_DHT, 1);         // solta o fio, o sensor responde

    rmt_rx_done_event_data_t r;
    if (xQueueReceive(fila_rx, &r, pdMS_TO_TICKS(50)) != pdTRUE) {
        rmt_disable(canal_rx);           // cancela a recepção pendente
        rmt_enable(canal_rx);
        return ESP_ERR_TIMEOUT;          // sensor desligado ou mal ligado
    }

    // junta os tempos em nível alto, na ordem em que chegaram
    uint16_t altos[64];
    int n = 0;
    for (size_t i = 0; i < r.num_symbols && n < 64; i++) {
        rmt_symbol_word_t s = r.received_symbols[i];
        if (s.level0 == 1 && s.duration0 > 0 && s.duration0 < 100) altos[n++] = s.duration0;
        if (s.level1 == 1 && s.duration1 > 0 && s.duration1 < 100 && n < 64) altos[n++] = s.duration1;
    }
    if (n < 40) {
        return ESP_ERR_INVALID_RESPONSE;
    }

    // os 40 últimos altos são os bits, os anteriores são a espera e a resposta do sensor
    uint8_t b[5] = {0};
    for (int i = 0; i < 40; i++) {
        int bit = altos[n - 40 + i] > 45;    // 26 us = 0, 70 us = 1
        b[i / 8] = (b[i / 8] << 1) | bit;
    }

    if ((uint8_t)(b[0] + b[1] + b[2] + b[3]) != b[4]) {
        return ESP_ERR_INVALID_CRC;
    }

#if DHT22
    *umidade = ((b[0] << 8) | b[1]) / 10.0f;
    *temperatura = (((b[2] & 0x7F) << 8) | b[3]) / 10.0f;
    if (b[2] & 0x80) {
        *temperatura = -*temperatura;    // bit 7 ligado: temperatura negativa
    }
#else
    *umidade = b[0];
    *temperatura = b[2] + b[3] / 10.0f;
#endif
    return ESP_OK;
}

void app_main(void)
{
    dht_iniciar();
    vTaskDelay(pdMS_TO_TICKS(2000));     // o sensor precisa de tempo depois de ligado

    while (1) {
        float umidade, temperatura;
        esp_err_t err = dht_ler(&umidade, &temperatura);
        if (err == ESP_OK) {
            ESP_LOGI(TAG, "%.1f graus, %.1f%% de umidade", temperatura, umidade);
        } else {
            ESP_LOGW(TAG, "falha na leitura: %s", esp_err_to_name(err));
        }
        vTaskDelay(pdMS_TO_TICKS(2500)); // DHT22 pede pelo menos 2 s entre leituras
    }
}
```

---

**Como o código separa os bits**

- O RMT grava tudo a partir da primeira borda: a subida quando o fio é solto, a espera de `20 us` a `40 us`, a resposta de `80 us` e os 40 bits

- O código não tenta adivinhar onde começam os bits. Ele junta todos os tempos em nível alto e pega os **40 últimos**, que são sempre os bits

- Tempos em alto acima de `100 us` são descartados, porque nenhum bit é tão longo. Isso remove o fio parado em alto depois do fim

- O limite de `45 us` fica entre os `26 us` do bit `0` e os `70 us` do bit `1`

---

**Erros comuns**

| Erro | Causa provável |
|------|----------------|
| `ESP_ERR_TIMEOUT` | sensor sem alimentação, fio de dados no pino errado, falta do pull-up |
| `ESP_ERR_INVALID_RESPONSE` | o sensor respondeu pela metade, comum em fios longos ou leituras rápidas demais |
| `ESP_ERR_INVALID_CRC` | ruído no fio, ou o modelo errado no `DHT22` do código |
| valores absurdos com checksum certo | o `#define DHT22` não corresponde ao sensor ligado |

> O `gpio_set_direction` vem **depois** do `rmt_new_rx_channel`. O RMT liga a entrada do pino ao canal, e o GPIO acrescenta a saída open drain sem desfazer essa ligação. Na ordem inversa, a configuração do pino feita pelo RMT pode desfazer a saída open drain
