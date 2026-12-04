**rmt_transmit**

> `driver/rmt_tx.h` — componente `esp_driver_rmt`

O `rmt_transmit` coloca na fila de um canal de TX uma sequência a ser gerada no pino, passando os dados por um encoder que os transforma em símbolos, e volta logo em seguida enquanto o hardware gera os pulsos sozinho, sem ocupar a CPU

```c
#include "driver/rmt_tx.h"

esp_err_t rmt_transmit(rmt_channel_handle_t tx_channel, rmt_encoder_handle_t encoder,
                       const void *payload, size_t payload_bytes,
                       const rmt_transmit_config_t *config);
```

- `tx_channel`: o canal de TX, já habilitado

- `encoder`: o encoder que transforma o `payload` em símbolos

- `payload`: os dados, no formato que o encoder espera

- `payload_bytes`: o tamanho do `payload` em bytes

- `config`: repetição e nível final do pino

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, `ESP_ERR_INVALID_STATE` com o canal desabilitado, ou `ESP_ERR_TIMEOUT` quando a fila está cheia e não andou

> Não espera a transmissão terminar. Para saber quando acabou, use o `rmt_tx_wait_all_done` ou o callback `on_trans_done` (ver `rmt_tx_wait_all_done.md`)

> O `payload` não é copiado. Ele precisa continuar válido até a transmissão terminar, então use um array `static`, global ou alocado, e não um array local de uma função que já retornou

---

**Campos da configuração**

| Campo | O que define |
|-------|--------------|
| `loop_count` | `0` envia uma vez. `-1` repete para sempre. Um número `N` repete `N` vezes nos chips que suportam, mas não no ESP32 clássico |
| `flags.eot_level` | o nível em que o pino fica depois do fim, `0` por padrão |

```c
rmt_transmit_config_t cfg = {
    .loop_count = 0,
    .flags.eot_level = 0,
};
ESP_ERROR_CHECK(rmt_transmit(tx, copia, pulsos, sizeof(pulsos), &cfg));
ESP_ERROR_CHECK(rmt_tx_wait_all_done(tx, -1));
```

---

**Repetindo por hardware**

Com `loop_count` em `-1`, o hardware repete a mesma sequência sem parar e sem o programa reenviar. Um único símbolo repetido gera uma onda com frequência fixa, que só para com o `rmt_disable`:

```c
// STEP a 1 kHz sem parar: 5 voltas por segundo de um NEMA 17 em passo inteiro
static const rmt_symbol_word_t passo = {
    .level0 = 1, .duration0 = 10,    // 10 us em alto
    .level1 = 0, .duration1 = 990,   // 990 us em baixo, período de 1 ms
};

rmt_transmit_config_t cfg = { .loop_count = -1 };
ESP_ERROR_CHECK(rmt_transmit(tx, copia, &passo, sizeof(passo), &cfg));

vTaskDelay(pdMS_TO_TICKS(2000));   // gira por 2 segundos
ESP_ERROR_CHECK(rmt_disable(tx));  // para os pulsos
ESP_ERROR_CHECK(rmt_enable(tx));   // canal pronto para a próxima transmissão
```

- No ESP32 clássico, o `loop_count` aceita só `0` e `-1`. Outros valores devolvem `ESP_ERR_NOT_SUPPORTED`. Os chips mais novos, como o ESP32-S3, aceitam um número de repetições

- Para uma quantidade exata de pulsos no ESP32 clássico, envie um array com um símbolo por pulso (ver `rmt_new_copy_encoder.md`)

- A sequência repetida precisa caber inteira na memória do canal

> Várias chamadas seguidas entram na fila do canal, até o `trans_queue_depth`, e são geradas uma depois da outra sem intervalo perceptível
