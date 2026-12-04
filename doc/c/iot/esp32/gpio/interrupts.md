**Interrupções**

> `driver/gpio.h` — componente `esp_driver_gpio`

Uma interrupção de GPIO faz o hardware chamar uma função do programa, a ISR, no instante em que o nível de um pino muda, sem que nenhuma task precise ficar lendo o pino em loop, o que permite reagir a sinais rápidos e deixar a CPU livre enquanto nada acontece

---

```text
gpio_config com intr_type      →  diz quando disparar
gpio_install_isr_service(0)    →  liga o serviço de interrupções por pino, uma vez no programa
gpio_isr_handler_add(pino, f)  →  liga a função f ao pino
         │
   o pino muda
         │
   f(arg) roda como ISR  →  avisa uma task por fila, semáforo ou notificação
```

---

**Tipos de disparo**

| `intr_type` | Dispara quando |
|-------------|----------------|
| `GPIO_INTR_DISABLE` | nunca, o padrão |
| `GPIO_INTR_POSEDGE` | o pino vai de `0` para `1` (borda de subida) |
| `GPIO_INTR_NEGEDGE` | o pino vai de `1` para `0` (borda de descida) |
| `GPIO_INTR_ANYEDGE` | qualquer mudança |
| `GPIO_INTR_LOW_LEVEL` | enquanto o pino estiver em `0` |
| `GPIO_INTR_HIGH_LEVEL` | enquanto o pino estiver em `1` |

- Com pull-up, apertar o botão é a borda de descida, `GPIO_INTR_NEGEDGE`

- As interrupções por nível disparam sem parar enquanto o nível se mantém. Elas precisam ser desligadas dentro da ISR, e são usadas para sinais de outros chips que ficam em `0` até serem atendidos

---

**Exemplo completo**

```c
#include "freertos/FreeRTOS.h"
#include "freertos/queue.h"
#include "driver/gpio.h"
#include "esp_log.h"

#define PINO_SENSOR GPIO_NUM_4

static const char *TAG = "isr";
static QueueHandle_t fila_eventos;

static void IRAM_ATTR isr_pino(void *arg)
{
    uint32_t pino = (uint32_t)arg;
    xQueueSendFromISR(fila_eventos, &pino, NULL);
}

static void tarefa_eventos(void *arg)
{
    uint32_t pino;
    while (1) {
        if (xQueueReceive(fila_eventos, &pino, portMAX_DELAY)) {
            ESP_LOGI(TAG, "GPIO %lu mudou, nível agora: %d", pino, gpio_get_level(pino));
        }
    }
}

void app_main(void)
{
    gpio_config_t cfg = {
        .pin_bit_mask = 1ULL << PINO_SENSOR,
        .mode = GPIO_MODE_INPUT,
        .pull_up_en = GPIO_PULLUP_ENABLE,
        .intr_type = GPIO_INTR_ANYEDGE,
    };
    ESP_ERROR_CHECK(gpio_config(&cfg));

    fila_eventos = xQueueCreate(10, sizeof(uint32_t));
    xTaskCreate(tarefa_eventos, "eventos", 3072, NULL, 10, NULL);

    ESP_ERROR_CHECK(gpio_install_isr_service(0));
    ESP_ERROR_CHECK(gpio_isr_handler_add(PINO_SENSOR, isr_pino, (void *)PINO_SENSOR));
}
```

- O `arg` do `gpio_isr_handler_add` chega na ISR. Passar o número do pino permite usar a mesma ISR para vários pinos

- A fila é criada antes do `gpio_isr_handler_add`, porque a ISR pode disparar logo depois dele

---

**Regras da ISR**

- `IRAM_ATTR`: coloca a função na IRAM. Sem ele, uma interrupção que chega enquanto a flash está sendo escrita, como em uma gravação na NVS, faz o chip travar com `Cache disabled but cached memory region accessed`

- Curta: nada de loops longos, `vTaskDelay`, `ESP_LOGx`, `printf` ou `malloc`

- Só funções `FromISR` do FreeRTOS (ver `../freertos/from-isr.md`)

- Variáveis globais alteradas na ISR e lidas em tasks precisam ser `volatile`

> Uma ISR que demora demais dispara o watchdog de interrupção, e o chip reinicia com `Interrupt wdt timeout on CPU0`. O trabalho de verdade fica sempre na task que recebe o aviso
