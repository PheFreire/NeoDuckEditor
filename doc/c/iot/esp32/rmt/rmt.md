**rmt**

> `driver/rmt_tx.h` e `driver/rmt_rx.h` — componente `esp_driver_rmt`

O RMT (remote control transceiver) é o periférico do ESP32 que gera e mede sequências de pulsos com precisão de microssegundos, representando o sinal como uma lista de pares nível e duração, e foi criado para controles remotos infravermelhos mas serve para qualquer protocolo de um fio baseado em tempo, como o do DHT, do receptor IR, de LEDs endereçáveis e para gerar pulsos de motor de passo sem ocupar a CPU

> Medir um pulso de `26 us` lendo o pino em um loop falha sempre que uma interrupção ou uma troca de task acontece no meio. O RMT registra cada mudança de nível em hardware, com a duração já contada, e só avisa o programa quando a sequência inteira terminou

```c
#include "driver/rmt_rx.h"

#define PINO_IR GPIO_NUM_39

static bool ao_receber(rmt_channel_handle_t canal, const rmt_rx_done_event_data_t *dados, void *ctx)
{
    BaseType_t acordou = pdFALSE;
    xQueueSendFromISR((QueueHandle_t)ctx, dados, &acordou);   // copia o resumo para a task
    return acordou == pdTRUE;
}

void app_main(void)
{
    rmt_rx_channel_config_t cfg = {
        .gpio_num = PINO_IR,
        .clk_src = RMT_CLK_SRC_DEFAULT,
        .resolution_hz = 1000000,          // 1 tick = 1 us
        .mem_block_symbols = 64,
    };
    rmt_channel_handle_t rx;
    ESP_ERROR_CHECK(rmt_new_rx_channel(&cfg, &rx));

    QueueHandle_t fila = xQueueCreate(1, sizeof(rmt_rx_done_event_data_t));
    rmt_rx_event_callbacks_t cbs = { .on_recv_done = ao_receber };
    ESP_ERROR_CHECK(rmt_rx_register_event_callbacks(rx, &cbs, fila));
    ESP_ERROR_CHECK(rmt_enable(rx));

    rmt_symbol_word_t simbolos[64];
    rmt_receive_config_t cfg_rx = {
        .signal_range_min_ns = 1250,       // ignora pulsos menores, ruído
        .signal_range_max_ns = 12000000,   // 12 ms sem mudança encerra a recepção
    };

    while (1) {
        ESP_ERROR_CHECK(rmt_receive(rx, simbolos, sizeof(simbolos), &cfg_rx));

        rmt_rx_done_event_data_t recebido;
        xQueueReceive(fila, &recebido, portMAX_DELAY);
        ESP_LOGI(TAG, "%u símbolos recebidos", (unsigned)recebido.num_symbols);
    }
}
```

---

**Conteúdo**

| Assunto | Ver |
|---------|-----|
| receptor de controle remoto com NEC | `../devices/ir-receiver.md` |
| sensor DHT11 e DHT22 | `../devices/dht.md` |
| pulsos do motor de passo com rampa | `../devices/stepper-a4988.md` |

- Cada função tem sua nota em `functions/`

---

**Símbolo**

O RMT não trabalha com bytes, e sim com **símbolos**. Cada símbolo tem 32 bits e descreve dois trechos do sinal, cada um com um nível e uma duração:

```c
typedef union {
    struct {
        uint16_t duration0 : 15;   // duração do primeiro trecho, em ticks
        uint16_t level0 : 1;       // nível do primeiro trecho, 0 ou 1
        uint16_t duration1 : 15;   // duração do segundo trecho
        uint16_t level1 : 1;       // nível do segundo trecho
    };
    uint32_t val;
} rmt_symbol_word_t;
```

```text
um bit 1 do NEC na saída do receptor IR, com 1 tick = 1 us

▁▁▁▁▁▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔
560 us   1690 us

{ .level0 = 0, .duration0 = 560, .level1 = 1, .duration1 = 1690 }
```

- A duração é contada em ticks, e o tamanho do tick vem do `resolution_hz` do canal. Com `1000000`, cada tick é `1 us`

- Cada duração tem 15 bits, no máximo `32767` ticks. Com tick de `1 us`, o maior trecho de um símbolo é de cerca de `32.7 ms`

- Uma duração `0` marca o fim da sequência

---

**Canais**

O ESP32 tem 8 canais de RMT, e cada um pode ser de transmissão (TX) ou de recepção (RX):

| Item | TX | RX |
|------|----|----|
| header | `driver/rmt_tx.h` | `driver/rmt_rx.h` |
| criação | `rmt_new_tx_channel` | `rmt_new_rx_channel` |
| o que faz | gera no pino a sequência de símbolos | grava as mudanças de nível do pino como símbolos |
| envio ou recebimento | `rmt_transmit`, com um encoder | `rmt_receive`, com um callback ao terminar |

- Os canais dividem uma memória de 512 símbolos, 64 por canal. Um canal com `mem_block_symbols` de `128` ocupa o espaço de dois

- No ESP32, um canal de TX transmite sequências maiores que a memória dele, porque o driver vai reabastecendo a memória por interrupção

---

**Ciclo de vida**

```text
rmt_new_tx_channel ou rmt_new_rx_channel   →  canal criado, desabilitado
rmt_rx_register_event_callbacks            →  só com o canal desabilitado
rmt_enable                                 →  canal pronto para uso
rmt_transmit ou rmt_receive                →  quantas vezes precisar
rmt_disable                                →  para o canal
rmt_del_channel                            →  libera o canal
```

| Função | O que faz | Ver |
|--------|-----------|-----|
| `rmt_new_tx_channel` | cria um canal de transmissão | `functions/rmt_new_tx_channel.md` |
| `rmt_new_rx_channel` | cria um canal de recepção | `functions/rmt_new_rx_channel.md` |
| `rmt_enable` | liga o canal | `functions/rmt_enable.md` |
| `rmt_disable` | desliga o canal | `functions/rmt_disable.md` |
| `rmt_del_channel` | libera o canal | `functions/rmt_del_channel.md` |
| `rmt_new_copy_encoder` | encoder que envia símbolos prontos | `functions/rmt_new_copy_encoder.md` |
| `rmt_new_bytes_encoder` | encoder que transforma bytes em símbolos | `functions/rmt_new_bytes_encoder.md` |
| `rmt_del_encoder` | libera um encoder | `functions/rmt_del_encoder.md` |
| `rmt_transmit` | envia uma sequência | `functions/rmt_transmit.md` |
| `rmt_tx_wait_all_done` | espera as transmissões terminarem | `functions/rmt_tx_wait_all_done.md` |
| `rmt_receive` | arma uma recepção | `functions/rmt_receive.md` |
| `rmt_rx_register_event_callbacks` | registra o callback de fim de recepção | `functions/rmt_rx_register_event_callbacks.md` |

---

**Como a recepção termina**

O canal de RX não sabe quantos pulsos virão. Ele usa dois limites de tempo, passados para o `rmt_receive`:

- `signal_range_min_ns`: pulsos mais curtos que isso são tratados como ruído e ignorados. No ESP32 o máximo é cerca de `3000 ns`

- `signal_range_max_ns`: um nível que fica parado por mais tempo que isso encerra a recepção. É o "silêncio" que marca o fim de um quadro

- Ao terminar, o driver chama o callback `on_recv_done` com os símbolos gravados, e o canal fica parado até o próximo `rmt_receive`

> O `signal_range_max_ns` precisa ser maior que o maior pulso **dentro** de um quadro e menor que o intervalo **entre** quadros. No NEC, o maior pulso é de `9 ms` e os quadros ficam a dezenas de milissegundos um do outro, por isso `12 ms`

---

**Encoders**

Na transmissão, o `rmt_transmit` não recebe símbolos direto, e sim dados e um **encoder**, que transforma esses dados em símbolos:

| Encoder | Entrada | Uso |
|---------|---------|-----|
| copy encoder | um array de `rmt_symbol_word_t` pronto | sequências montadas no código, como pulsos de motor de passo |
| bytes encoder | um array de bytes | protocolos onde cada bit tem um formato fixo, como LEDs endereçáveis |
| encoder próprio | qualquer estrutura | protocolos com cabeçalho e partes diferentes, como o NEC completo |

---

**Especificações**

- Os callbacks rodam dentro de uma interrupção: valem as mesmas regras de uma ISR, sem espera, sem `ESP_LOGx` e só funções `FromISR` (ver `../freertos/from-isr.md`)

- O buffer passado para o `rmt_receive` e os dados passados para o `rmt_transmit` precisam continuar válidos até a operação terminar. Variáveis locais de uma função que já retornou causam corrupção de memória

- O RMT usa a matriz de GPIO e funciona em quase qualquer pino. Pinos só de entrada, de `34` a `39`, servem para RX mas não para TX
