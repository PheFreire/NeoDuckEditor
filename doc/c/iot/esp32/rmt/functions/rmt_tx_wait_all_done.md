**rmt_tx_wait_all_done**

> `driver/rmt_tx.h` — componente `esp_driver_rmt`

O `rmt_tx_wait_all_done` bloqueia a task até todas as transmissões na fila de um canal de TX terminarem, ou até o tempo limite acabar, e é a forma de saber que os pulsos já saíram do pino antes de reaproveitar o buffer, mudar outro pino ou desligar o canal

```c
#include "driver/rmt_tx.h"

esp_err_t rmt_tx_wait_all_done(rmt_channel_handle_t tx_channel, int timeout_ms);
```

- `tx_channel`: o canal de TX

- `timeout_ms`: o tempo máximo de espera em milissegundos, ou `-1` para esperar o quanto for preciso

---

> Devolve `ESP_OK` quando tudo terminou, ou `ESP_ERR_TIMEOUT` quando o tempo acabou antes

> Com uma transmissão em `loop_count` de `-1`, ela nunca termina, e esperar com `-1` trava a task para sempre

---

```c
// muda o sentido só depois do último pulso do movimento anterior
ESP_ERROR_CHECK(rmt_transmit(tx, copia, rampa, sizeof(rampa), &cfg_tx));
ESP_ERROR_CHECK(rmt_tx_wait_all_done(tx, -1));
gpio_set_level(PINO_DIR, 1);
```

---

**Callback em vez de espera**

Quando a task não pode ficar parada, o callback `on_trans_done` avisa o fim de cada transmissão por interrupção:

```c
static bool ao_terminar(rmt_channel_handle_t canal, const rmt_tx_done_event_data_t *dados, void *ctx)
{
    BaseType_t acordou = pdFALSE;
    vTaskNotifyGiveFromISR((TaskHandle_t)ctx, &acordou);   // acorda a task que esperava
    return acordou == pdTRUE;
}

rmt_tx_event_callbacks_t cbs = { .on_trans_done = ao_terminar };
ESP_ERROR_CHECK(rmt_tx_register_event_callbacks(tx, &cbs, xTaskGetCurrentTaskHandle()));   // antes do rmt_enable
```

> O callback roda dentro de uma interrupção, com as mesmas regras de uma ISR (ver `../../freertos/from-isr.md`)
