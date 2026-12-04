**rmt_del_encoder**

> `driver/rmt_encoder.h` — componente `esp_driver_rmt`

O `rmt_del_encoder` libera um encoder criado pelo `rmt_new_copy_encoder`, pelo `rmt_new_bytes_encoder` ou por um encoder próprio, devolvendo a memória que ele ocupava

```c
#include "driver/rmt_encoder.h"

esp_err_t rmt_del_encoder(rmt_encoder_handle_t encoder);
```

- `encoder`: o handle do encoder, que fica inválido depois da chamada

---

> Devolve `ESP_OK` ou `ESP_ERR_INVALID_ARG`

> Nenhuma transmissão pode estar usando o encoder. Espere com o `rmt_tx_wait_all_done` antes de liberar (ver `rmt_tx_wait_all_done.md`)

---

```c
ESP_ERROR_CHECK(rmt_tx_wait_all_done(tx, -1));
ESP_ERROR_CHECK(rmt_del_encoder(copia));
ESP_ERROR_CHECK(rmt_disable(tx));
ESP_ERROR_CHECK(rmt_del_channel(tx));
```
