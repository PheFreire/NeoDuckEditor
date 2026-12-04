**Receptor IR de controle remoto**

> dispositivo externo — componente `esp_driver_rmt`

O receptor IR, como o VS1838B, é lido por um canal de RX do RMT que grava cada quadro enviado pelo controle remoto como uma lista de símbolos, e o código compara a duração de cada pulso com os tempos do protocolo NEC para extrair o endereço e o comando da tecla apertada, tratando também o código de repetição de uma tecla segurada

> O protocolo NEC, a ligação do receptor e os outros protocolos estão em `doc/c/iot/hardware/sensors/ir-receiver.md`

---

**Ligação**

```text
VS1838B          ESP32
OUT ──────────── GPIO 39
GND ──────────── GND
VCC ──────────── 3.3 V
```

---

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "freertos/queue.h"
#include "driver/rmt_rx.h"
#include "esp_log.h"

#define PINO_IR GPIO_NUM_39

static const char *TAG = "ir";
static QueueHandle_t fila_rx;

static bool ao_receber(rmt_channel_handle_t canal, const rmt_rx_done_event_data_t *dados, void *ctx)
{
    BaseType_t acordou = pdFALSE;
    xQueueSendFromISR(fila_rx, dados, &acordou);
    return acordou == pdTRUE;
}

// tolerância de 25% para mais ou para menos
static bool perto(uint32_t medido, uint32_t esperado)
{
    return medido > esperado * 3 / 4 && medido < esperado * 5 / 4;
}

// devolve true e preenche endereço e comando quando o quadro é um NEC válido
static bool nec_decodificar(const rmt_symbol_word_t *s, size_t n, uint8_t *endereco, uint8_t *comando)
{
    if (n < 33 || !perto(s[0].duration0, 9000) || !perto(s[0].duration1, 4500)) {
        return false;                    // não começa com o cabeçalho de 9 ms e 4.5 ms
    }

    uint32_t dados = 0;
    for (int i = 0; i < 32; i++) {
        const rmt_symbol_word_t *b = &s[1 + i];
        if (!perto(b->duration0, 560)) {
            return false;
        }
        if (perto(b->duration1, 1690)) {
            dados |= 1UL << i;           // bit 1, menos significativo primeiro
        } else if (!perto(b->duration1, 560)) {
            return false;
        }
    }

    uint8_t end = dados & 0xFF;
    uint8_t end_inv = (dados >> 8) & 0xFF;
    uint8_t cmd = (dados >> 16) & 0xFF;
    uint8_t cmd_inv = (dados >> 24) & 0xFF;

    if ((uint8_t)(cmd ^ cmd_inv) != 0xFF) {
        return false;                    // o comando não confere com o invertido
    }
    if ((uint8_t)(end ^ end_inv) != 0xFF) {
        ESP_LOGD(TAG, "NEC estendido, endereço de 16 bits 0x%04lx", dados & 0xFFFF);
    }

    *endereco = end;
    *comando = cmd;
    return true;
}

static bool nec_repeticao(const rmt_symbol_word_t *s, size_t n)
{
    return n >= 1 && n <= 3 && perto(s[0].duration0, 9000) && perto(s[0].duration1, 2250);
}

void app_main(void)
{
    rmt_rx_channel_config_t cfg = {
        .gpio_num = PINO_IR,
        .clk_src = RMT_CLK_SRC_DEFAULT,
        .resolution_hz = 1000000,        // 1 tick = 1 us
        .mem_block_symbols = 64,
    };
    rmt_channel_handle_t rx;
    ESP_ERROR_CHECK(rmt_new_rx_channel(&cfg, &rx));

    fila_rx = xQueueCreate(1, sizeof(rmt_rx_done_event_data_t));
    rmt_rx_event_callbacks_t cbs = { .on_recv_done = ao_receber };
    ESP_ERROR_CHECK(rmt_rx_register_event_callbacks(rx, &cbs, NULL));
    ESP_ERROR_CHECK(rmt_enable(rx));

    static rmt_symbol_word_t simbolos[64];
    rmt_receive_config_t cfg_rx = {
        .signal_range_min_ns = 1250,
        .signal_range_max_ns = 12000000, // 12 ms: maior que o cabeçalho de 9 ms
    };

    uint8_t ultimo_comando = 0;
    bool tem_ultimo = false;

    while (1) {
        ESP_ERROR_CHECK(rmt_receive(rx, simbolos, sizeof(simbolos), &cfg_rx));

        rmt_rx_done_event_data_t r;
        xQueueReceive(fila_rx, &r, portMAX_DELAY);

        uint8_t endereco, comando;
        if (nec_decodificar(r.received_symbols, r.num_symbols, &endereco, &comando)) {
            ESP_LOGI(TAG, "endereço 0x%02x, comando 0x%02x", endereco, comando);
            ultimo_comando = comando;
            tem_ultimo = true;
        } else if (nec_repeticao(r.received_symbols, r.num_symbols) && tem_ultimo) {
            ESP_LOGI(TAG, "repetição do comando 0x%02x", ultimo_comando);
        } else {
            ESP_LOGD(TAG, "quadro desconhecido com %u símbolos", (unsigned)r.num_symbols);
        }
    }
}
```

---

**Como os símbolos aparecem**

A saída do receptor fica em alto parada e vai para baixo nas rajadas. Cada símbolo junta uma rajada (`level0 = 0`) com o intervalo em alto que vem depois (`level1 = 1`):

| Símbolo | `duration0` (baixo) | `duration1` (alto) |
|---------|---------------------|--------------------|
| `s[0]` | cerca de `9000` | cerca de `4500`, ou `2250` na repetição |
| `s[1]` a `s[32]` | cerca de `560` | `560` para bit `0`, `1690` para bit `1` |
| `s[33]` | cerca de `560` | `0`, o fim do quadro |

- O último intervalo em alto não tem fim, porque o fio fica parado. O RMT grava `0` nele e encerra a recepção depois de `12 ms`

- A tolerância de 25% cobre a variação entre controles e a imprecisão do receptor

---

**Usando as teclas**

Depois de anotar os comandos do controle, eles viram constantes:

```c
#define TECLA_CIMA 0x18
#define TECLA_BAIXO 0x52
#define TECLA_OK 0x1C

switch (comando) {
case TECLA_CIMA:  servo_mover(angulo_atual + 10, 5); break;
case TECLA_BAIXO: servo_mover(angulo_atual - 10, 5); break;
case TECLA_OK:    rele_definir(!rele_ligado); break;
}
```

> Os valores acima são de um controle comum de kits, e servem só de exemplo. Rode o programa, aperte cada tecla e anote os valores do seu controle

> O `ESP_LOGD` não aparece com o nível de log padrão. Para ver os quadros desconhecidos e os endereços estendidos, aumente o nível com `esp_log_level_set("ir", ESP_LOG_DEBUG)` (ver `../system/logging.md`)
