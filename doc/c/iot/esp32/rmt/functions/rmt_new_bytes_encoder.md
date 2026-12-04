**rmt_new_bytes_encoder**

> `driver/rmt_encoder.h` — componente `esp_driver_rmt`

O `rmt_new_bytes_encoder` cria um encoder que transforma cada bit de um array de bytes em um símbolo, usando um símbolo fixo para o bit `0` e outro para o bit `1`, o que resolve os protocolos onde todo bit tem o mesmo formato e só a duração dos níveis muda

```c
#include "driver/rmt_encoder.h"

esp_err_t rmt_new_bytes_encoder(const rmt_bytes_encoder_config_t *config,
                                rmt_encoder_handle_t *ret_encoder);
```

- `config`: os símbolos do bit `0` e do bit `1`, e a ordem dos bits

- `ret_encoder`: onde o handle do encoder é escrito

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG` ou `ESP_ERR_NO_MEM`

> Com esse encoder, o `payload` do `rmt_transmit` é um array de bytes e o `payload_bytes` é a quantidade de bytes

---

**Campos da configuração**

| Campo | O que define |
|-------|--------------|
| `bit0` | o símbolo enviado para cada bit `0` |
| `bit1` | o símbolo enviado para cada bit `1` |
| `flags.msb_first` | `1` envia o bit mais significativo primeiro, `0` o menos significativo |

```c
// bits no formato dos LEDs endereçáveis WS2812, com tick de 0.1 us (resolution_hz = 10000000)
rmt_bytes_encoder_config_t cfg = {
    .bit0 = { .level0 = 1, .duration0 = 3, .level1 = 0, .duration1 = 9 },   // 0.3 us alto, 0.9 us baixo
    .bit1 = { .level0 = 1, .duration0 = 9, .level1 = 0, .duration1 = 3 },   // 0.9 us alto, 0.3 us baixo
    .flags.msb_first = 1,
};
rmt_encoder_handle_t bytes;
ESP_ERROR_CHECK(rmt_new_bytes_encoder(&cfg, &bytes));

uint8_t cores[3] = { 0x10, 0x00, 0x00 };   // um LED: verde, vermelho, azul
rmt_transmit_config_t cfg_tx = { .loop_count = 0 };
ESP_ERROR_CHECK(rmt_transmit(tx, bytes, cores, sizeof(cores), &cfg_tx));
```

---

> O bytes encoder envia só os bits. Protocolos com cabeçalho, como o início de `9 ms` do NEC, ou com um intervalo de reset no fim, combinam o bytes encoder com um copy encoder dentro de um encoder próprio. Para sinais com poucos quadros, montar o array de símbolos inteiro e usar o copy encoder é mais simples (ver `rmt_new_copy_encoder.md`)
