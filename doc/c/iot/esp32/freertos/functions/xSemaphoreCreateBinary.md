**xSemaphoreCreateBinary**

> `freertos/semphr.h` — componente `freertos`

O `xSemaphoreCreateBinary` cria um semáforo binário, uma bandeira que só pode estar cheia ou vazia, usada para uma task ou ISR avisar outra task que um evento aconteceu

```c
#include "freertos/FreeRTOS.h"
#include "freertos/semphr.h"

SemaphoreHandle_t xSemaphoreCreateBinary(void);
```

---

> Devolve o handle do semáforo, ou `NULL` se faltou memória

> Nasce **vazio**. O primeiro `xSemaphoreTake` espera até alguém dar um `xSemaphoreGive`

> Dar `Give` duas vezes sem ninguém pegar não acumula, o segundo `Give` devolve `pdFALSE`

---

```c
static SemaphoreHandle_t sinal_botao;

static void IRAM_ATTR isr_botao(void *arg)
{
    BaseType_t acordou = pdFALSE;
    xSemaphoreGiveFromISR(sinal_botao, &acordou);
    if (acordou) {
        portYIELD_FROM_ISR();
    }
}

static void tarefa_botao(void *arg)
{
    while (1) {
        xSemaphoreTake(sinal_botao, portMAX_DELAY);
        ESP_LOGI(TAG, "botão");
    }
}

void app_main(void)
{
    sinal_botao = xSemaphoreCreateBinary();
    // configura o GPIO e registra isr_botao
    xTaskCreate(tarefa_botao, "botao", 2048, NULL, 5, NULL);
}
```

> Para contar eventos sem perder nenhum, como pulsos que chegam mais rápido que a task consome, use o `xSemaphoreCreateCounting(maximo, inicial)`, que acumula até `maximo`
