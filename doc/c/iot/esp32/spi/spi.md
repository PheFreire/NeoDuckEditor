**spi**

> `driver/spi_master.h` — componente `esp_driver_spi`

O SPI é um barramento serial síncrono de quatro fios, com um clock, uma linha de dados em cada sentido e um fio de seleção por dispositivo, onde o ESP32 como mestre envia e recebe bytes ao mesmo tempo em velocidades de dezenas de MHz, e é o meio usado por cartões SD, displays coloridos, memórias e alguns sensores

> No I2C, cada dispositivo tem um endereço e todos dividem os mesmos dois fios. No SPI não existe endereço: o mestre escolhe com quem fala colocando em nível baixo o fio CS daquele dispositivo, e os outros ignoram o barramento

```c
#include "driver/spi_master.h"

#define PINO_SCLK GPIO_NUM_18
#define PINO_MOSI GPIO_NUM_23
#define PINO_MISO GPIO_NUM_19
#define PINO_CS GPIO_NUM_5

void app_main(void)
{
    spi_bus_config_t cfg_bus = {
        .sclk_io_num = PINO_SCLK,
        .mosi_io_num = PINO_MOSI,
        .miso_io_num = PINO_MISO,
        .quadwp_io_num = -1,             // não usado no SPI comum
        .quadhd_io_num = -1,
    };
    ESP_ERROR_CHECK(spi_bus_initialize(SPI3_HOST, &cfg_bus, SPI_DMA_CH_AUTO));

    spi_device_interface_config_t cfg_dev = {
        .clock_speed_hz = 1000000,       // 1 MHz
        .mode = 0,
        .spics_io_num = PINO_CS,
        .queue_size = 4,
    };
    spi_device_handle_t sensor;
    ESP_ERROR_CHECK(spi_bus_add_device(SPI3_HOST, &cfg_dev, &sensor));

    spi_transaction_t t = {
        .length = 16,                    // 16 bits: envia 2 bytes e recebe 2 bytes
        .flags = SPI_TRANS_USE_TXDATA | SPI_TRANS_USE_RXDATA,
        .tx_data = { 0xD0 | 0x80, 0x00 },   // pede a leitura do registrador 0xD0
    };
    ESP_ERROR_CHECK(spi_device_polling_transmit(sensor, &t));
    ESP_LOGI(TAG, "id: 0x%02x", t.rx_data[1]);
}
```

---

**Conteúdo**

| Assunto | Ver |
|---------|-----|
| cartão SD pelo SPI, com sistema de arquivos FAT | `../storage/sd-card.md` |
| o barramento visto pelo hardware | `doc/c/iot/hardware/modules/sd-card.md` |

- Cada função tem sua nota em `functions/`

---

**Os quatro fios**

| Fio | Nome | Sentido |
|-----|------|---------|
| `SCLK` | clock | mestre para o dispositivo |
| `MOSI` | master out, slave in | mestre para o dispositivo |
| `MISO` | master in, slave out | dispositivo para o mestre |
| `CS` | chip select, ativo em nível baixo | mestre para o dispositivo, um fio por dispositivo |

```text
                ┌──────────── SCLK, MOSI, MISO ────────────┐
ESP32 ──────────┤                                          │
  CS1 ─────────────── dispositivo 1                        │
  CS2 ─────────────── dispositivo 2 ───────────────────────┘
```

- A cada pulso de clock, um bit sai pelo MOSI e um bit entra pelo MISO ao mesmo tempo. Enviar 8 bits é também receber 8 bits

- Para ler um dado, o mestre envia bytes de preenchimento, normalmente `0x00` ou `0xFF`, só para gerar o clock enquanto o dispositivo responde

---

**Barramentos do ESP32**

| Host | Nome antigo | Uso |
|------|-------------|-----|
| `SPI1_HOST` | — | ligado à flash interna, não use |
| `SPI2_HOST` | HSPI | livre |
| `SPI3_HOST` | VSPI | livre |

| Host | SCLK | MOSI | MISO | CS |
|------|------|------|------|----|
| `SPI2_HOST` | `14` | `13` | `12` | `15` |
| `SPI3_HOST` | `18` | `23` | `19` | `5` |

- Esses são os pinos `IO_MUX`, ligados direto ao periférico. Qualquer outro pino funciona pela matriz de GPIO, com o clock limitado a cerca de `26 MHz`

- Prefira o `SPI3_HOST` com os pinos da tabela. Os pinos do `SPI2_HOST` incluem o `12` e o `15`, que são pinos de boot (ver `../concepts/pinout.md`)

- Vários dispositivos dividem o mesmo host. Cada `spi_bus_add_device` recebe seu próprio pino de CS

---

**Modos**

O modo diz em qual nível o clock fica parado e em qual borda o dado é lido. O certo para cada dispositivo está na folha de dados dele:

| Modo | Clock parado | Dado lido na |
|------|--------------|--------------|
| `0` | baixo | subida |
| `1` | baixo | descida |
| `2` | alto | descida |
| `3` | alto | subida |

- O modo `0` é o mais comum, usado pelo cartão SD e pela maioria dos sensores

- Um modo errado faz os bytes chegarem deslocados de um bit, como `0x60` no lugar de `0xC0`

---

**Ciclo de vida**

```text
spi_bus_initialize       →  configura os pinos e o DMA do host
spi_bus_add_device       →  registra um dispositivo com seu CS, velocidade e modo
spi_device_transmit      →  quantas transações precisar
spi_bus_remove_device    →  remove o dispositivo
spi_bus_free             →  libera o host, depois de remover todos os dispositivos
```

| Função | O que faz | Ver |
|--------|-----------|-----|
| `spi_bus_initialize` | configura um host SPI e seus pinos | `functions/spi_bus_initialize.md` |
| `spi_bus_add_device` | registra um dispositivo no barramento | `functions/spi_bus_add_device.md` |
| `spi_device_transmit` | faz uma transação e espera terminar | `functions/spi_device_transmit.md` |
| `spi_device_polling_transmit` | faz uma transação curta sem interrupção | `functions/spi_device_polling_transmit.md` |
| `spi_bus_remove_device` | remove um dispositivo | `functions/spi_bus_remove_device.md` |
| `spi_bus_free` | libera o host | `functions/spi_bus_free.md` |

---

**Transação**

Toda comunicação é uma `spi_transaction_t`, que descreve quanto enviar e onde guardar o que chegar:

| Campo | O que é |
|-------|---------|
| `length` | o tamanho da transação em **bits**, não em bytes |
| `tx_buffer` | ponteiro para os bytes a enviar, ou `NULL` para enviar zeros |
| `rx_buffer` | ponteiro para onde os bytes recebidos vão, ou `NULL` para descartar |
| `tx_data`, `rx_data` | 4 bytes dentro da própria struct, usados com as flags `SPI_TRANS_USE_TXDATA` e `SPI_TRANS_USE_RXDATA` |
| `rxlength` | quantos bits receber, `0` para o mesmo valor de `length` |

- Para até 4 bytes, `tx_data` e `rx_data` dispensam buffers separados

- Para mais bytes, use `tx_buffer` e `rx_buffer`, com o `length` igual a `8 *` a quantidade de bytes

> O CS desce no começo da transação e sobe no fim, sozinho. Um comando que precisa de várias transações seguidas com o CS sempre em baixo pede a flag `SPI_TRANS_CS_KEEP_ACTIVE` e o `spi_device_acquire_bus`

---

**Especificações**

- Com DMA, os buffers precisam estar na RAM interna. Variáveis locais e globais comuns já estão. Strings constantes ficam na flash, e o driver copia para um buffer temporário antes de enviar, com um pequeno custo

- O `spi_device_transmit` bloqueia a task até a transação terminar. Uma task por dispositivo, ou um mutex, evita misturar comandos de duas tasks no mesmo dispositivo

- A velocidade máxima depende do dispositivo e do comprimento dos fios. Em protoboard com jumpers, acima de `10 MHz` os erros começam a aparecer
