**xTaskCreate**

> `freertos/task.h` — componente `freertos`

O `xTaskCreate` cria uma nova task a partir de uma função, alocando a pilha e a estrutura de controle na heap, e coloca a task no estado pronta para o escalonador começar a rodá-la em qualquer um dos núcleos

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"

BaseType_t xTaskCreate(TaskFunction_t pvTaskCode,
                       const char *const pcName,
                       const uint32_t usStackDepth,
                       void *const pvParameters,
                       UBaseType_t uxPriority,
                       TaskHandle_t *const pxCreatedTask);
```

- `pvTaskCode`: a função da task, no formato `void funcao(void *arg)`

- `pcName`: um nome para a task, usado só em depuração e nas mensagens de erro, como `stack overflow in task sensor`. Até 15 caracteres

- `usStackDepth`: o tamanho da pilha em **bytes** no ESP-IDF

- `pvParameters`: o ponteiro entregue no `arg` da função. `NULL` se não precisar

- `uxPriority`: a prioridade, de `0` a `24`. Maior é mais importante

- `pxCreatedTask`: onde gravar o `TaskHandle_t` da task criada. `NULL` se não precisar

---

> Devolve `pdPASS` se a task foi criada, ou `errCOULD_NOT_ALLOCATE_REQUIRED_MEMORY` se faltou heap para a pilha

> Uma task de prioridade maior que a de quem chamou começa a rodar antes do `xTaskCreate` voltar

> A função da task nunca pode chegar no fim com `return`. Para encerrar, ela chama `vTaskDelete(NULL)` (ver `vTaskDelete.md`)

---

```c
static void tarefa(void *arg)
{
    while (1) {
        ESP_LOGI(TAG, "rodando");
        vTaskDelay(pdMS_TO_TICKS(1000));
    }
}

void app_main(void)
{
    TaskHandle_t handle = NULL;

    if (xTaskCreate(tarefa, "tarefa", 3072, NULL, 5, &handle) != pdPASS) {
        ESP_LOGE(TAG, "sem memória para criar a task");
    }
}
```

> No FreeRTOS original o tamanho da pilha é em palavras de 4 bytes. Exemplos escritos para outros microcontroladores com `xTaskCreate(..., 1024, ...)` dão 4 KB lá e só 1 KB no ESP-IDF, o que estoura a pilha na hora
