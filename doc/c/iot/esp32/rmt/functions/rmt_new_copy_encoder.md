**rmt_new_copy_encoder**

> `driver/rmt_encoder.h` — componente `esp_driver_rmt`

O `rmt_new_copy_encoder` cria o encoder mais simples do RMT, que copia para o canal um array de `rmt_symbol_word_t` já montado pelo programa, sem nenhuma conversão, usado quando o código calcula cada pulso por conta própria

```c
#include "driver/rmt_encoder.h"

esp_err_t rmt_new_copy_encoder(const rmt_copy_encoder_config_t *config,
                               rmt_encoder_handle_t *ret_encoder);
```

- `config`: a configuração, uma struct sem campos usados até agora

- `ret_encoder`: onde o handle do encoder é escrito

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG` ou `ESP_ERR_NO_MEM`

> Com esse encoder, o `payload` do `rmt_transmit` é o array de símbolos e o `payload_bytes` é o tamanho dele em bytes, `sizeof` do array

> O mesmo encoder pode ser usado em vários canais e em várias transmissões, desde que uma transmissão termine antes da próxima começar com ele

---

```c
rmt_copy_encoder_config_t cfg = {};
rmt_encoder_handle_t copia;
ESP_ERROR_CHECK(rmt_new_copy_encoder(&cfg, &copia));

// três pulsos de 100 us com intervalos de 400 us
static const rmt_symbol_word_t pulsos[] = {
    { .level0 = 1, .duration0 = 100, .level1 = 0, .duration1 = 400 },
    { .level0 = 1, .duration0 = 100, .level1 = 0, .duration1 = 400 },
    { .level0 = 1, .duration0 = 100, .level1 = 0, .duration1 = 400 },
};

rmt_transmit_config_t cfg_tx = { .loop_count = 0 };
ESP_ERROR_CHECK(rmt_transmit(tx, copia, pulsos, sizeof(pulsos), &cfg_tx));
```

---

**Montando a sequência em tempo de execução**

O array pode ser calculado antes de cada transmissão, como uma rampa de aceleração de motor de passo:

```c
#define PASSOS 400
static rmt_symbol_word_t rampa[PASSOS];   // static: precisa continuar válido durante a transmissão

for (int i = 0; i < PASSOS; i++) {
    uint32_t periodo_us = 2000 - i * 4;   // de 2000 us até 404 us, acelerando
    rampa[i] = (rmt_symbol_word_t){
        .level0 = 1, .duration0 = 10,                 // pulso de STEP de 10 us
        .level1 = 0, .duration1 = periodo_us - 10,    // resto do período em baixo
    };
}

ESP_ERROR_CHECK(rmt_transmit(tx, copia, rampa, sizeof(rampa), &cfg_tx));
```

> Cada símbolo ocupa 4 bytes. Uma sequência de 3200 passos ocupa `12.8 KB` de RAM, então para movimentos longos divida em partes: a rampa em um array e o trecho de velocidade constante em transmissões menores repetidas (ver `rmt_transmit.md`)
