**rmt_enable**

> `driver/rmt_common.h` — componente `esp_driver_rmt`

O `rmt_enable` liga um canal do RMT criado pelo `rmt_new_tx_channel` ou pelo `rmt_new_rx_channel`, ativando as interrupções e o clock do canal, e só depois dele o canal aceita o `rmt_transmit` ou o `rmt_receive`

```c
#include "driver/rmt_tx.h"   // ou rmt_rx.h, os dois incluem o rmt_common.h

esp_err_t rmt_enable(rmt_channel_handle_t channel);
```

- `channel`: o handle do canal

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG` com handle inválido, ou `ESP_ERR_INVALID_STATE` quando o canal já está habilitado

> Callbacks são registrados antes do `rmt_enable`. Depois dele, o `rmt_rx_register_event_callbacks` falha com `ESP_ERR_INVALID_STATE`

---

```c
ESP_ERROR_CHECK(rmt_new_rx_channel(&cfg, &rx));
ESP_ERROR_CHECK(rmt_rx_register_event_callbacks(rx, &cbs, fila));   // antes
ESP_ERROR_CHECK(rmt_enable(rx));
ESP_ERROR_CHECK(rmt_receive(rx, simbolos, sizeof(simbolos), &cfg_rx));
```

> Um canal habilitado mantém o gerenciamento de energia travado, impedindo o light sleep automático. Desabilite com `rmt_disable` quando o canal ficar muito tempo sem uso (ver `rmt_disable.md`)
