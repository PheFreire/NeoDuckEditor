**Módulo relé**

> dispositivo externo — componente `esp_driver_gpio`

O módulo relé é acionado por um único GPIO configurado como saída, e o cuidado do lado do ESP32 está em tratar a lógica invertida dos módulos ativos em nível baixo e em deixar o pino no nível de desligado antes de configurá-lo, para o relé não dar um clique durante o boot

> A teoria do relé, os contatos, o optoacoplador e o problema de módulos de `5 V` com pinos de `3.3 V` estão em `doc/c/iot/hardware/switching/relay.md`

---

**Ligação**

```text
módulo relé      ESP32
VCC ──────────── 3.3 V   (lado do optoacoplador, com o jumper JD-VCC removido)
JD-VCC ───────── 5 V     (bobina, pelo pino 5V da placa ou por fonte própria)
GND ──────────── GND
IN ───────────── GPIO 23
```

- Em módulos sem o jumper JD-VCC, ligue `VCC` em `5 V` e teste se o relé desliga com o pino em `1`

---

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "driver/gpio.h"
#include "esp_log.h"

#define PINO_RELE GPIO_NUM_23
#define RELE_LIGADO 0        // módulo ativo em nível baixo
#define RELE_DESLIGADO 1

static const char *TAG = "rele";

static void rele_iniciar(void)
{
    gpio_set_level(PINO_RELE, RELE_DESLIGADO);   // primeiro o nível, depois a direção

    gpio_config_t cfg = {
        .pin_bit_mask = 1ULL << PINO_RELE,
        .mode = GPIO_MODE_OUTPUT,
    };
    ESP_ERROR_CHECK(gpio_config(&cfg));
}

static void rele_definir(bool ligado)
{
    gpio_set_level(PINO_RELE, ligado ? RELE_LIGADO : RELE_DESLIGADO);
    ESP_LOGI(TAG, "relé %s", ligado ? "ligado" : "desligado");
}

void app_main(void)
{
    rele_iniciar();

    while (1) {
        rele_definir(true);
        vTaskDelay(pdMS_TO_TICKS(2000));
        rele_definir(false);
        vTaskDelay(pdMS_TO_TICKS(2000));
    }
}
```

- `RELE_LIGADO` e `RELE_DESLIGADO` escondem a lógica invertida. Para um módulo ativo em nível alto, só os dois valores mudam

- O `gpio_set_level` antes do `gpio_config` grava o nível no registrador de saída, e o pino já começa em `1` quando vira saída

---

**Guardando o estado**

Um relé que controla algo importante, como uma bomba ou um aquecedor, pode voltar ao último estado depois de um reinício guardando o estado na NVS:

```c
static void rele_definir_e_salvar(nvs_handle_t nvs, bool ligado)
{
    rele_definir(ligado);
    nvs_set_i32(nvs, "rele", ligado);
    nvs_commit(nvs);
}
```

> Gravar na flash a cada mudança desgasta a memória se o relé muda muitas vezes por minuto. Para mudanças frequentes, grave só depois de alguns segundos sem mudança (ver `../nvs/nvs.md`)

---

**Tempo mínimo entre mudanças**

Um sensor perto do limite, como um termostato, pode mandar ligar e desligar várias vezes por segundo. Isso desgasta o relé e o aparelho ligado nele:

```c
static int64_t ultima_mudanca_us = 0;
static bool estado = false;

static void rele_pedir(bool ligado)
{
    int64_t agora = esp_timer_get_time();
    if (ligado != estado && agora - ultima_mudanca_us > 30 * 1000000LL) {   // no mínimo 30 s
        estado = ligado;
        ultima_mudanca_us = agora;
        rele_definir(ligado);
    }
}
```

> Relés não servem para PWM. Para controlar potência ou velocidade, use um MOSFET (ver `mosfet-load.md`)
