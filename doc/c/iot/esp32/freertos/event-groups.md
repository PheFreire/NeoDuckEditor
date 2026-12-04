**Event groups**

> `freertos/event_groups.h` — componente `freertos`

Um event group é um conjunto de bits, cada um representando uma condição, que as tasks ligam e desligam, permitindo que outra task espere até que um bit, alguns bits ou todos eles estejam ligados, o que é o jeito padrão do ESP-IDF de esperar o Wi-Fi conectar

```c
#define BIT_WIFI_OK    BIT0
#define BIT_SENSOR_OK  BIT1

static EventGroupHandle_t eventos;

static void tarefa_envio(void *arg)
{
    // espera os dois bits ao mesmo tempo, sem apagar eles
    xEventGroupWaitBits(eventos, BIT_WIFI_OK | BIT_SENSOR_OK, pdFALSE, pdTRUE, portMAX_DELAY);
    ESP_LOGI(TAG, "Wi-Fi e sensor prontos, começando a enviar");
    // ...
}

void app_main(void)
{
    eventos = xEventGroupCreate();
    xTaskCreate(tarefa_envio, "envio", 4096, NULL, 5, NULL);

    iniciar_sensor();
    xEventGroupSetBits(eventos, BIT_SENSOR_OK);

    iniciar_wifi();   // o handler de evento liga o BIT_WIFI_OK ao receber o IP
}
```

---

- No ESP-IDF cada event group tem 24 bits utilizáveis, de `BIT0` a `BIT23`

- Os bits ficam ligados até alguém desligar. Diferente de uma fila, um bit ligado duas vezes continua sendo só um bit

- Várias tasks podem esperar o mesmo bit, e todas acordam quando ele liga

| Função | O que faz | Ver |
|--------|-----------|-----|
| `xEventGroupCreate` | cria o grupo, com todos os bits em `0` | `functions/xEventGroupCreate.md` |
| `xEventGroupSetBits` | liga bits | `functions/xEventGroupSetBits.md` |
| `xEventGroupClearBits` | desliga bits | `functions/xEventGroupClearBits.md` |
| `xEventGroupWaitBits` | espera bits ligarem | `functions/xEventGroupWaitBits.md` |

> As macros `BIT0` a `BIT31` vêm do `esp_bit_defs.h`, incluído pelos headers do ESP-IDF. `BIT3` é o mesmo que `(1 << 3)`
