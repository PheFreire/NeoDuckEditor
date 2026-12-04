**Cartão SD pelo SPI**

> `esp_vfs_fat.h`, `driver/sdspi_host.h` e `sdmmc_cmd.h` — componentes `fatfs`, `esp_driver_sdspi` e `sdmmc`

O cartão SD é ligado no ESP32 pelo barramento SPI e montado com o `esp_vfs_fat_sdspi_mount`, que inicializa o cartão, lê a partição FAT e registra o caminho `"/sdcard"` no VFS, deixando o cartão pronto para ser usado com as funções de arquivo da `stdio.h`

> O módulo, a alimentação de `5 V` e o formato do cartão estão em `doc/c/iot/hardware/modules/sd-card.md`. Formate o cartão em FAT32 no computador antes de começar

---

**Ligação**

```text
módulo SD        ESP32
VCC ──────────── 5 V    (módulo com regulador)
GND ──────────── GND
CS ───────────── GPIO 5
SCK ──────────── GPIO 18
MOSI ─────────── GPIO 23
MISO ─────────── GPIO 19
```

- São os pinos `IO_MUX` do `SPI3_HOST`, que permitem o clock máximo (ver `../spi/spi.md`)

- O GPIO 5 é um pino de boot que precisa estar em alto no reset. O CS do cartão fica em alto parado, então não atrapalha

- O MISO do cartão precisa de pull-up. Os módulos já têm, e o soquete solto pede um resistor de `10k` para o `3.3 V`

---

```c
#include <stdio.h>
#include "esp_vfs_fat.h"
#include "sdmmc_cmd.h"
#include "driver/sdspi_host.h"
#include "esp_log.h"

#define PINO_CS GPIO_NUM_5
#define PINO_SCK GPIO_NUM_18
#define PINO_MOSI GPIO_NUM_23
#define PINO_MISO GPIO_NUM_19
#define PONTO_MONTAGEM "/sdcard"

static const char *TAG = "sd";

static sdmmc_card_t *sd_montar(void)
{
    sdmmc_host_t host = SDSPI_HOST_DEFAULT();
    host.slot = SPI3_HOST;                 // o padrão é o SPI2_HOST

    spi_bus_config_t cfg_bus = {
        .mosi_io_num = PINO_MOSI,
        .miso_io_num = PINO_MISO,
        .sclk_io_num = PINO_SCK,
        .quadwp_io_num = -1,
        .quadhd_io_num = -1,
        .max_transfer_sz = 4000,
    };
    ESP_ERROR_CHECK(spi_bus_initialize(host.slot, &cfg_bus, SDSPI_DEFAULT_DMA));

    sdspi_device_config_t cfg_slot = SDSPI_DEVICE_CONFIG_DEFAULT();
    cfg_slot.gpio_cs = PINO_CS;
    cfg_slot.host_id = host.slot;

    esp_vfs_fat_sdmmc_mount_config_t cfg_montagem = {
        .format_if_mount_failed = false,   // nunca apaga o cartão sozinho
        .max_files = 5,
        .allocation_unit_size = 16 * 1024,
    };

    sdmmc_card_t *cartao;
    esp_err_t err = esp_vfs_fat_sdspi_mount(PONTO_MONTAGEM, &host, &cfg_slot, &cfg_montagem, &cartao);
    if (err != ESP_OK) {
        ESP_LOGE(TAG, "falha ao montar: %s", esp_err_to_name(err));
        spi_bus_free(host.slot);
        return NULL;
    }

    sdmmc_card_print_info(stdout, cartao);
    return cartao;
}

void app_main(void)
{
    sdmmc_card_t *cartao = sd_montar();
    if (cartao == NULL) {
        return;
    }

    FILE *f = fopen(PONTO_MONTAGEM "/teste.txt", "w");
    if (f == NULL) {
        ESP_LOGE(TAG, "não abriu o arquivo");
    } else {
        fprintf(f, "olá do ESP32\n");
        fclose(f);                         // grava de verdade no cartão
    }

    f = fopen(PONTO_MONTAGEM "/teste.txt", "r");
    if (f != NULL) {
        char linha[64];
        if (fgets(linha, sizeof(linha), f) != NULL) {
            ESP_LOGI(TAG, "lido: %s", linha);
        }
        fclose(f);
    }

    esp_vfs_fat_sdcard_unmount(PONTO_MONTAGEM, cartao);
    spi_bus_free(SPI3_HOST);
    ESP_LOGI(TAG, "cartão desmontado, pode remover");
}
```

```text
Name: SD16G
Type: SDHC
Speed: 20.00 MHz (limit: 20.00 MHz)
Size: 14910MB
...
I (412) sd: lido: olá do ESP32
I (420) sd: cartão desmontado, pode remover
```

- `PONTO_MONTAGEM "/teste.txt"` junta as duas strings na compilação, formando `"/sdcard/teste.txt"`

- O nome `teste.txt` cabe no formato 8.3, que é o único aceito na configuração padrão (ver `files.md`)

- O `CMakeLists.txt` do componente `main` precisa de `fatfs` no `REQUIRES` quando a lista de dependências é declarada (ver `../tooling/build-system.md`)

---

**Erros na montagem**

| Erro ou mensagem | Causa provável |
|------------------|----------------|
| `ESP_ERR_TIMEOUT`, `sdmmc_init_ocr: send_op_cond returned 0x107` | o cartão não respondeu: sem cartão, fio errado, sem alimentação ou sem pull-up no MISO |
| `ESP_ERR_INVALID_RESPONSE`, `ESP_ERR_INVALID_CRC` | ruído ou fios longos, baixe a velocidade |
| `ESP_FAIL`, `failed to mount card` | o cartão respondeu, mas não tem um FAT válido: formatado em exFAT ou NTFS, ou sem partição |
| `ESP_ERR_INVALID_STATE` | o barramento SPI ou o ponto de montagem já estão em uso |

- O `ESP_FAIL` com `format_if_mount_failed` em `true` formataria o cartão, apagando tudo. Deixe em `false` e formate no computador

---

**Baixando a velocidade**

O `SDSPI_HOST_DEFAULT` usa `20 MHz`. Em protoboard ou com fios longos, uma velocidade menor resolve erros de CRC e de resposta:

```c
sdmmc_host_t host = SDSPI_HOST_DEFAULT();
host.slot = SPI3_HOST;
host.max_freq_khz = 5000;                  // 5 MHz
```

- A inicialização do cartão sempre acontece a `400 kHz`, e só depois a velocidade sobe para o `max_freq_khz`

---

**Cartão e outros dispositivos SPI**

O cartão pode dividir o barramento com outros dispositivos SPI, cada um com seu CS:

- Inicialize o barramento uma única vez, monte o cartão e depois adicione os outros dispositivos com o `spi_bus_add_device` no mesmo host

- Durante a inicialização o cartão precisa de clocks com o CS em alto. Mantenha o CS dos outros dispositivos em alto, com pull-up, até a montagem terminar

> O ESP32 também tem um periférico SDMMC nativo, com 4 linhas de dados e velocidade bem maior, mas os pinos são fixos e incluem pinos de boot (`2`, `12` e `15`). Para registro de dados de sensores, o SPI é mais simples e rápido o bastante
