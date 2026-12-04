**spi_device_transmit**

> `driver/spi_master.h` — componente `esp_driver_spi`

O `spi_device_transmit` executa uma transação SPI com um dispositivo, enviando e recebendo ao mesmo tempo a quantidade de bits pedida, e bloqueia a task até a transação terminar, usando interrupção e DMA para não ocupar a CPU durante a transferência

```c
#include "driver/spi_master.h"

esp_err_t spi_device_transmit(spi_device_handle_t handle, spi_transaction_t *trans_desc);
```

- `handle`: o dispositivo

- `trans_desc`: a descrição da transação, com o tamanho em bits e os buffers

---

> Devolve `ESP_OK` ou `ESP_ERR_INVALID_ARG`, como um `length` maior que o `max_transfer_sz` do barramento

> Os dados recebidos ficam no `rx_buffer` ou no `rx_data` da própria transação quando a função devolve

---

**Enviando e recebendo um bloco**

```c
uint8_t envio[32] = { 0x03, 0x00, 0x00, 0x00 };   // comando de leitura e endereço 0
uint8_t resposta[32];

spi_transaction_t t = {
    .length = 8 * sizeof(envio),          // em bits
    .tx_buffer = envio,
    .rx_buffer = resposta,
};
ESP_ERROR_CHECK(spi_device_transmit(memoria, &t));
// os 4 primeiros bytes de resposta chegaram enquanto o comando saía, os dados começam em resposta[4]
```

- O `length` é sempre em bits. Esquecer o `8 *` envia um oitavo do que se pretendia

- Enviar e receber acontecem juntos, então `resposta` tem o mesmo tamanho de `envio`

---

**Quando usar cada forma**

| Função | Como espera | Melhor para |
|--------|-------------|-------------|
| `spi_device_transmit` | dorme até a interrupção de fim | blocos grandes, como gravar um setor do cartão |
| `spi_device_polling_transmit` | fica checando o fim, sem dormir | poucos bytes, como ler um registrador |

> Para transações de poucos bytes, o tempo de entrar e sair da interrupção é maior que o da própria transferência. Nesses casos o `spi_device_polling_transmit` é mais rápido (ver `spi_device_polling_transmit.md`)
