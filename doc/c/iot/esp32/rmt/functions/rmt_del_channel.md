**rmt_del_channel**

> `driver/rmt_common.h` — componente `esp_driver_rmt`

O `rmt_del_channel` libera um canal do RMT e a memória que ele reservava, devolvendo o canal para ser usado por um novo `rmt_new_tx_channel` ou `rmt_new_rx_channel`, e solta o pino que estava ligado a ele

```c
#include "driver/rmt_tx.h"

esp_err_t rmt_del_channel(rmt_channel_handle_t channel);
```

- `channel`: o handle do canal, que fica inválido depois da chamada

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, ou `ESP_ERR_INVALID_STATE` quando o canal ainda está habilitado

> O canal precisa estar desabilitado. A ordem é `rmt_disable` e depois `rmt_del_channel` (ver `rmt_disable.md`)

> Os encoders são independentes do canal e são liberados à parte, com o `rmt_del_encoder` (ver `rmt_del_encoder.md`)

---

```c
ESP_ERROR_CHECK(rmt_disable(rx));
ESP_ERROR_CHECK(rmt_del_channel(rx));
rx = NULL;
```
