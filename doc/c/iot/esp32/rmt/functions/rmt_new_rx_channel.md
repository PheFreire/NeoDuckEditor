**rmt_new_rx_channel**

> `driver/rmt_rx.h` — componente `esp_driver_rmt`

O `rmt_new_rx_channel` reserva um canal do RMT para recepção, ligando-o a um pino de entrada com a resolução de tempo escolhida, e devolve o handle que o `rmt_receive` usa para gravar as mudanças de nível desse pino como símbolos

```c
#include "driver/rmt_rx.h"

esp_err_t rmt_new_rx_channel(const rmt_rx_channel_config_t *config,
                             rmt_channel_handle_t *ret_chan);
```

- `config`: a configuração do canal

- `ret_chan`: onde o handle do canal é escrito

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG` com configuração inválida, `ESP_ERR_NOT_FOUND` quando todos os canais de RX já estão em uso, ou `ESP_ERR_NO_MEM`

> O canal nasce desabilitado. O callback é registrado antes do `rmt_enable` (ver `rmt_rx_register_event_callbacks.md`)

> Configura o pino como entrada. Ele pode continuar sendo usado como saída pelo GPIO ao mesmo tempo, o que permite protocolos de um fio como o do DHT

---

**Campos da configuração**

| Campo | O que define |
|-------|--------------|
| `gpio_num` | o pino de entrada |
| `clk_src` | a fonte de clock, normalmente `RMT_CLK_SRC_DEFAULT` |
| `resolution_hz` | quantos ticks por segundo. `1000000` faz cada tick valer `1 us` |
| `mem_block_symbols` | quantos símbolos cabem em uma recepção, no mínimo `64` no ESP32 |
| `flags.invert_in` | inverte o sinal lido antes de gravar |
| `flags.with_dma` | usa DMA, não disponível no ESP32 clássico |

```c
rmt_rx_channel_config_t cfg = {
    .gpio_num = GPIO_NUM_39,
    .clk_src = RMT_CLK_SRC_DEFAULT,
    .resolution_hz = 1000000,     // 1 tick = 1 us
    .mem_block_symbols = 64,
};
rmt_channel_handle_t rx;
ESP_ERROR_CHECK(rmt_new_rx_channel(&cfg, &rx));
```

---

**Tamanho da memória**

Sem DMA, uma recepção inteira precisa caber na memória do canal:

| Sinal | Símbolos por quadro | `mem_block_symbols` |
|-------|---------------------|---------------------|
| NEC do controle remoto | 34 | `64` |
| DHT11 e DHT22 | cerca de 42 | `64` |
| sinais longos, como o de um ar-condicionado | mais de 100 | `128` ou `192` |

- Quando o quadro tem mais símbolos do que a memória, a recepção é cortada e os últimos símbolos se perdem

- Cada bloco extra de 64 símbolos ocupa o espaço de um canal a mais

> Com `resolution_hz` de `1000000`, o `signal_range_max_ns` do `rmt_receive` não pode passar de cerca de `32 ms`, o maior tempo que um símbolo representa (ver `rmt_receive.md`)
