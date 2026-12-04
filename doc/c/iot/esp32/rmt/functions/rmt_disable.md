**rmt_disable**

> `driver/rmt_common.h` — componente `esp_driver_rmt`

O `rmt_disable` desliga um canal do RMT, interrompendo uma transmissão ou recepção em andamento e desativando as interrupções do canal, que volta ao estado em que estava logo depois de criado

```c
#include "driver/rmt_tx.h"

esp_err_t rmt_disable(rmt_channel_handle_t channel);
```

- `channel`: o handle do canal

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG`, ou `ESP_ERR_INVALID_STATE` quando o canal não está habilitado

> A transmissão em andamento é interrompida no meio. Para terminar o que já foi enviado, chame o `rmt_tx_wait_all_done` antes (ver `rmt_tx_wait_all_done.md`)

> É obrigatório antes do `rmt_del_channel` e permite registrar novos callbacks

---

```c
rmt_tx_wait_all_done(tx, -1);   // espera os pulsos acabarem
rmt_disable(tx);
rmt_del_channel(tx);
```
