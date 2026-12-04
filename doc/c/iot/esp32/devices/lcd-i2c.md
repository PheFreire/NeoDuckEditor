**Display LCD com adaptador I2C**

> dispositivo externo — componente `esp_driver_i2c`

O display LCD 16x2 ou 20x4 com o adaptador PCF8574 é controlado pelo I2C do ESP32 escrevendo bytes no adaptador, onde cada bit vira um pino do display, e o código monta sobre isso o envio em duas metades de 4 bits com o pulso no pino E, a sequência de inicialização e funções para posicionar o cursor e escrever texto

> O mapeamento dos bits do adaptador, os comandos do HD44780 e a sequência de inicialização estão em `doc/c/iot/hardware/modules/lcd-hd44780.md`

---

**Ligação**

```text
adaptador I2C    ESP32
GND ──────────── GND
VCC ──────────── 5 V
SDA ──────────── GPIO 21   (com conversor de nível, ver a nota de teoria)
SCL ──────────── GPIO 22
```

- Antes de tudo, confirme o endereço com o scanner de I2C. Os mais comuns são `0x27` e `0x3F` (ver `../i2c/functions/i2c_master_probe.md`)

---

```c
#include <stdio.h>
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "driver/i2c_master.h"
#include "esp_rom_sys.h"

#define LCD_ENDERECO 0x27
#define LCD_RS 0x01
#define LCD_EN 0x04
#define LCD_LUZ 0x08

static i2c_master_dev_handle_t lcd;

// envia 4 bits com um pulso em E: o display lê na descida
static void lcd_metade(uint8_t metade, uint8_t rs)
{
    uint8_t base = (metade << 4) | LCD_LUZ | rs;
    uint8_t pulso[2] = { base | LCD_EN, base };
    ESP_ERROR_CHECK(i2c_master_transmit(lcd, pulso, sizeof(pulso), 100));
}

static void lcd_byte(uint8_t valor, uint8_t rs)
{
    lcd_metade(valor >> 4, rs);          // metade de cima primeiro
    lcd_metade(valor & 0x0F, rs);
}

static void lcd_comando(uint8_t cmd)
{
    lcd_byte(cmd, 0);
    if (cmd == 0x01 || cmd == 0x02) {
        esp_rom_delay_us(2000);          // limpar e início levam 2 ms
    }
}

static void lcd_iniciar(i2c_master_bus_handle_t bus)
{
    i2c_device_config_t cfg = {
        .dev_addr_length = I2C_ADDR_BIT_LEN_7,
        .device_address = LCD_ENDERECO,
        .scl_speed_hz = 100000,
    };
    ESP_ERROR_CHECK(i2c_master_bus_add_device(bus, &cfg, &lcd));

    vTaskDelay(pdMS_TO_TICKS(50));       // espera o display ligar
    lcd_metade(0x3, 0); esp_rom_delay_us(5000);
    lcd_metade(0x3, 0); esp_rom_delay_us(5000);
    lcd_metade(0x3, 0); esp_rom_delay_us(1000);
    lcd_metade(0x2, 0); esp_rom_delay_us(1000);   // agora em 4 bits

    lcd_comando(0x28);                   // 4 bits, 2 linhas, 5x8
    lcd_comando(0x0C);                   // display ligado, sem cursor
    lcd_comando(0x06);                   // cursor anda para a direita
    lcd_comando(0x01);                   // limpa
}

static void lcd_cursor(int linha, int coluna)
{
    static const uint8_t inicio[] = { 0x00, 0x40, 0x14, 0x54 };
    lcd_comando(0x80 | (inicio[linha] + coluna));
}

static void lcd_escrever(const char *texto)
{
    while (*texto) {
        lcd_byte((uint8_t)*texto++, LCD_RS);
    }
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

    lcd_iniciar(bus);
    lcd_cursor(0, 0);
    lcd_escrever("Ola, ESP32");

    int segundos = 0;
    while (1) {
        char linha[17];                  // 16 colunas mais o \0
        snprintf(linha, sizeof(linha), "ligado: %4d s", segundos++);
        lcd_cursor(1, 0);
        lcd_escrever(linha);
        vTaskDelay(pdMS_TO_TICKS(1000));
    }
}
```

- O `enable_internal_pullup` fica desligado porque o adaptador já tem os resistores de pull-up

- Cada `lcd_metade` é uma transação I2C de 2 bytes. Em `100 kHz` ela leva cerca de `0.3 ms`, tempo de sobra para os `40 us` que cada comando do display pede

- Os acentos não existem na tabela do display, por isso `"Ola"` sem acento

---

**Atualizando sem piscar**

Limpar a tela com `0x01` antes de cada atualização faz o display piscar e leva `2 ms`. Escreva por cima, com o texto completando a largura da linha:

```c
char linha[17];
snprintf(linha, sizeof(linha), "%-16s", texto);   // completa com espaços até 16 colunas
lcd_cursor(0, 0);
lcd_escrever(linha);
```

- O `%-16s` alinha à esquerda e preenche o resto com espaços, apagando o que sobrou do texto anterior (ver `doc/c/string/casting/snprintf.md`)

---

**Luz de fundo**

O bit `LCD_LUZ` vai em todo byte enviado. Para apagar a luz, o valor passa a vir de uma variável:

```c
static uint8_t luz = LCD_LUZ;

static void lcd_luz(bool acesa)
{
    luz = acesa ? LCD_LUZ : 0;
    uint8_t b = luz;
    i2c_master_transmit(lcd, &b, 1, 100);   // aplica na hora, sem pulso em E
}

// em lcd_metade: uint8_t base = (metade << 4) | luz | rs;
```

> Se o LCD e o RTC estão no mesmo barramento, o mesmo `bus` recebe os dois dispositivos, cada um com seu endereço. Duas tasks usando o display ao mesmo tempo misturam as metades dos bytes, então proteja as funções do LCD com um mutex (ver `../freertos/semaphores.md`)
