**uxTaskGetStackHighWaterMark**

> `freertos/task.h` — componente `freertos`

O `uxTaskGetStackHighWaterMark` devolve o menor espaço livre que a pilha de uma task já teve desde que ela foi criada, mostrando quanto da pilha nunca foi usado e permitindo ajustar o tamanho passado no `xTaskCreate`

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"

UBaseType_t uxTaskGetStackHighWaterMark(TaskHandle_t xTask);
```

- `xTask`: o handle da task, ou `NULL` para a própria task

---

> Devolve a menor quantidade de pilha livre já registrada, em bytes no ESP-IDF

> Perto de `0` quer dizer que a task quase estourou. Um valor alto quer dizer pilha sobrando

---

```c
static void tarefa(void *arg)
{
    while (1) {
        fazer_tudo_que_a_task_faz();

        ESP_LOGI(TAG, "pilha nunca usada: %u bytes", uxTaskGetStackHighWaterMark(NULL));
        vTaskDelay(pdMS_TO_TICKS(5000));
    }
}
```

```text
I (5300) app: pilha nunca usada: 1840 bytes
```

- No exemplo, uma task criada com `4096` bytes usou no máximo `2256`. Dá para reduzir para uns `3000`, mantendo folga

> Meça depois de passar por todos os caminhos do código, inclusive os de erro, que costumam ter `printf` e chamadas extras. Medir só no caminho normal subestima o uso
