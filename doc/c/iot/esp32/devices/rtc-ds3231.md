**RTC DS3231**

> dispositivo externo — componente `esp_driver_i2c` e a `time.h`

O módulo RTC DS3231 é lido pelo I2C do ESP32 buscando os 7 registradores de data e hora em uma única transação, convertendo cada um de BCD para número e montando uma `struct tm`, que é usada para acertar o relógio do sistema com o `settimeofday`, e a partir daí o programa usa as funções normais da `time.h`

> Os registradores, o BCD, o bit `OSF` e o problema da bateria do módulo ZS-042 estão em `doc/c/iot/hardware/modules/rtc-ds3231.md`

---

**Ligação**

```text
DS3231           ESP32
VCC ──────────── 3.3 V
GND ──────────── GND
SDA ──────────── GPIO 21
SCL ──────────── GPIO 22
```

---

```c
#include <time.h>
#include <sys/time.h>
#include <stdlib.h>
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "driver/i2c_master.h"
#include "esp_log.h"

#define RTC_ENDERECO 0x68

static const char *TAG = "rtc";
static i2c_master_dev_handle_t rtc;

static uint8_t bcd_para_num(uint8_t bcd) { return (bcd >> 4) * 10 + (bcd & 0x0F); }
static uint8_t num_para_bcd(uint8_t num) { return ((num / 10) << 4) | (num % 10); }

static esp_err_t rtc_ler(struct tm *t)
{
    uint8_t reg = 0x00;
    uint8_t r[7];
    esp_err_t err = i2c_master_transmit_receive(rtc, &reg, 1, r, sizeof(r), 100);
    if (err != ESP_OK) {
        return err;
    }

    *t = (struct tm){
        .tm_sec  = bcd_para_num(r[0] & 0x7F),
        .tm_min  = bcd_para_num(r[1] & 0x7F),
        .tm_hour = bcd_para_num(r[2] & 0x3F),
        .tm_mday = bcd_para_num(r[4] & 0x3F),
        .tm_mon  = bcd_para_num(r[5] & 0x1F) - 1,   // RTC de 1 a 12, struct tm de 0 a 11
        .tm_year = bcd_para_num(r[6]) + 100,        // RTC de 00 a 99, struct tm em anos desde 1900
        .tm_isdst = 0,
    };
    return ESP_OK;
}

static esp_err_t rtc_gravar(const struct tm *t)
{
    uint8_t dados[8] = {
        0x00,                               // registrador inicial
        num_para_bcd(t->tm_sec),
        num_para_bcd(t->tm_min),
        num_para_bcd(t->tm_hour),           // bit 6 em 0: modo de 24 horas
        (uint8_t)(t->tm_wday + 1),          // 1 a 7
        num_para_bcd(t->tm_mday),
        num_para_bcd(t->tm_mon + 1),
        num_para_bcd(t->tm_year - 100),
    };
    return i2c_master_transmit(rtc, dados, sizeof(dados), 100);
}

static bool rtc_parou(void)
{
    uint8_t reg = 0x0F, status;
    ESP_ERROR_CHECK(i2c_master_transmit_receive(rtc, &reg, 1, &status, 1, 100));
    return status & 0x80;                   // bit OSF: o oscilador parou em algum momento
}

static void rtc_limpar_osf(void)
{
    uint8_t reg = 0x0F, status;
    ESP_ERROR_CHECK(i2c_master_transmit_receive(rtc, &reg, 1, &status, 1, 100));
    uint8_t dados[2] = { 0x0F, status & ~0x80 };
    ESP_ERROR_CHECK(i2c_master_transmit(rtc, dados, sizeof(dados), 100));
}

void app_main(void)
{
    i2c_master_bus_config_t cfg_bus = {
        .i2c_port = I2C_NUM_0,
        .sda_io_num = GPIO_NUM_21,
        .scl_io_num = GPIO_NUM_22,
        .clk_source = I2C_CLK_SRC_DEFAULT,
        .glitch_ignore_cnt = 7,
    };
    i2c_master_bus_handle_t bus;
    ESP_ERROR_CHECK(i2c_new_master_bus(&cfg_bus, &bus));

    i2c_device_config_t cfg = {
        .dev_addr_length = I2C_ADDR_BIT_LEN_7,
        .device_address = RTC_ENDERECO,
        .scl_speed_hz = 100000,
    };
    ESP_ERROR_CHECK(i2c_master_bus_add_device(bus, &cfg, &rtc));

    if (rtc_parou()) {
        // primeira vez ou bateria acabou: acerta com uma data fixa, em UTC
        struct tm inicial = { .tm_year = 2026 - 1900, .tm_mon = 11, .tm_mday = 2,
                              .tm_hour = 15, .tm_min = 0, .tm_sec = 0, .tm_wday = 3 };
        ESP_ERROR_CHECK(rtc_gravar(&inicial));
        rtc_limpar_osf();
        ESP_LOGW(TAG, "relógio estava parado, acertado com a data inicial");
    }

    // copia a hora do RTC para o relógio do sistema
    struct tm t;
    ESP_ERROR_CHECK(rtc_ler(&t));
    struct timeval tv = { .tv_sec = mktime(&t) };   // TZ ainda não definido: mktime trata t como UTC
    settimeofday(&tv, NULL);

    setenv("TZ", "<-03>3", 1);               // a partir daqui, a hora local é a de Brasília
    tzset();

    while (1) {
        time_t agora = time(NULL);
        struct tm local;
        localtime_r(&agora, &local);

        char texto[32];
        strftime(texto, sizeof(texto), "%d/%m/%Y %H:%M:%S", &local);
        ESP_LOGI(TAG, "%s", texto);
        vTaskDelay(pdMS_TO_TICKS(1000));
    }
}
```

- Depois do `settimeofday`, o relógio do sistema conta sozinho. O RTC só é lido de novo no próximo boot, ou de tempos em tempos para corrigir o desvio

- O `mktime` trata a `struct tm` como hora local. Chamado antes de definir o `TZ`, a hora local é UTC, e o valor do RTC é interpretado corretamente como UTC

- A string `"<-03>3"` é o formato POSIX do `TZ`: o nome entre `< >` e quantas horas somar à hora local para chegar em UTC

---

**Acertando o RTC pela internet**

Com Wi-Fi, a hora certa vem por SNTP e é gravada no RTC, que passa a ser a referência quando a rede cai:

```c
// depois de a hora do sistema ter sido acertada pela rede
time_t agora = time(NULL);
struct tm utc;
gmtime_r(&agora, &utc);                      // grava em UTC, independente do TZ
ESP_ERROR_CHECK(rtc_gravar(&utc));
```

- O `gmtime_r` devolve a hora em UTC, que é o que o RTC guarda (ver `doc/c/time/conversion/gmtime.md`)

> As funções `mktime`, `localtime_r` e `strftime` são as mesmas da biblioteca padrão do C (ver `doc/c/time/summary.md`)
