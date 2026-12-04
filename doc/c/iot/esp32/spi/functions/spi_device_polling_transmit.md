**spi_device_polling_transmit**

> `driver/spi_master.h` — componente `esp_driver_spi`

O `spi_device_polling_transmit` executa uma transação SPI como o `spi_device_transmit`, mas espera o fim checando o periférico em um loop em vez de dormir até uma interrupção, o que deixa transações curtas bem mais rápidas em troca de ocupar a CPU enquanto elas duram

```c
#include "driver/spi_master.h"

esp_err_t spi_device_polling_transmit(spi_device_handle_t handle, spi_transaction_t *trans_desc);
```

- `handle`: o dispositivo

- `trans_desc`: a descrição da transação

---

> Devolve `ESP_OK` ou `ESP_ERR_INVALID_ARG`

> Ocupa a CPU durante toda a transação. Para blocos grandes ou clocks lentos, prefira o `spi_device_transmit` (ver `spi_device_transmit.md`)

---

**Lendo um registrador**

O padrão de muitos sensores SPI é enviar o endereço do registrador com o bit 7 ligado para pedir leitura, e receber o valor no byte seguinte:

```c
static uint8_t ler_registrador(spi_device_handle_t dev, uint8_t reg)
{
    spi_transaction_t t = {
        .length = 16,                              // endereço e um byte de preenchimento
        .flags = SPI_TRANS_USE_TXDATA | SPI_TRANS_USE_RXDATA,
        .tx_data = { reg | 0x80, 0x00 },           // bit 7 em 1: leitura
    };
    ESP_ERROR_CHECK(spi_device_polling_transmit(dev, &t));
    return t.rx_data[1];                           // rx_data[0] chegou enquanto o endereço saía
}

static void escrever_registrador(spi_device_handle_t dev, uint8_t reg, uint8_t valor)
{
    spi_transaction_t t = {
        .length = 16,
        .flags = SPI_TRANS_USE_TXDATA,
        .tx_data = { reg & 0x7F, valor },          // bit 7 em 0: escrita
    };
    ESP_ERROR_CHECK(spi_device_polling_transmit(dev, &t));
}
```

> A convenção do bit 7 é comum, mas não universal. Alguns dispositivos usam um comando separado para leitura e escrita. Confira na folha de dados
