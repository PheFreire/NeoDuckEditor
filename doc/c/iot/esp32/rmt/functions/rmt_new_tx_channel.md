**rmt_new_tx_channel**

> `driver/rmt_tx.h` — componente `esp_driver_rmt`

O `rmt_new_tx_channel` reserva um canal do RMT para transmissão, ligando-o a um pino de saída com a resolução de tempo escolhida, e devolve o handle que o `rmt_transmit` usa para gerar sequências de pulsos nesse pino

```c
#include "driver/rmt_tx.h"

esp_err_t rmt_new_tx_channel(const rmt_tx_channel_config_t *config,
                             rmt_channel_handle_t *ret_chan);
```

- `config`: a configuração do canal

- `ret_chan`: onde o handle do canal é escrito

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG` com configuração inválida, `ESP_ERR_NOT_FOUND` quando todos os canais de TX já estão em uso, ou `ESP_ERR_NO_MEM`

> O canal nasce desabilitado. Ele só transmite depois do `rmt_enable` (ver `rmt_enable.md`)

---

**Campos da configuração**

| Campo | O que define |
|-------|--------------|
| `gpio_num` | o pino de saída |
| `clk_src` | a fonte de clock, normalmente `RMT_CLK_SRC_DEFAULT` |
| `resolution_hz` | quantos ticks por segundo. `1000000` faz cada tick valer `1 us` |
| `mem_block_symbols` | quantos símbolos de memória o canal reserva, no mínimo `64` no ESP32 |
| `trans_queue_depth` | quantos `rmt_transmit` podem ficar na fila esperando, normalmente `4` |
| `flags.invert_out` | inverte o sinal na saída |
| `flags.with_dma` | usa DMA, não disponível no ESP32 clássico |

```c
rmt_tx_channel_config_t cfg = {
    .gpio_num = GPIO_NUM_26,
    .clk_src = RMT_CLK_SRC_DEFAULT,
    .resolution_hz = 1000000,     // 1 tick = 1 us
    .mem_block_symbols = 64,
    .trans_queue_depth = 4,
};
rmt_channel_handle_t tx;
ESP_ERROR_CHECK(rmt_new_tx_channel(&cfg, &tx));
ESP_ERROR_CHECK(rmt_enable(tx));
```

---

**Escolhendo a resolução**

| `resolution_hz` | Tick | Maior trecho de um símbolo |
|-----------------|------|----------------------------|
| `10000000` | `0.1 us` | cerca de `3.3 ms` |
| `1000000` | `1 us` | cerca de `32.7 ms` |
| `100000` | `10 us` | cerca de `327 ms` |

- A resolução define a precisão e o maior tempo representável, já que cada duração tem só 15 bits

- `1000000` atende quase todos os protocolos de sensores e motores

> Fora das transmissões o pino fica em nível baixo, ou no nível escolhido em `flags.eot_level` do `rmt_transmit`. Para um sinal ativo em nível baixo, como o de um LED ligado ao `3.3 V`, use `flags.invert_out`
