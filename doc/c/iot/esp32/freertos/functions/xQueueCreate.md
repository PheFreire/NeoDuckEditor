**xQueueCreate**

> `freertos/queue.h` — componente `freertos`

O `xQueueCreate` cria uma fila com espaço para uma quantidade fixa de itens de um tamanho fixo, alocando toda a memória de uma vez na heap, e devolve o handle usado pelas funções de envio e recebimento

```c
#include "freertos/FreeRTOS.h"
#include "freertos/queue.h"

QueueHandle_t xQueueCreate(UBaseType_t uxQueueLength, UBaseType_t uxItemSize);
```

- `uxQueueLength`: quantos itens cabem na fila ao mesmo tempo

- `uxItemSize`: o tamanho de cada item em bytes, normalmente `sizeof` do tipo enviado

---

> Devolve o handle da fila, ou `NULL` se faltou memória

> A memória usada é `uxQueueLength * uxItemSize` mais uma estrutura de controle

> A fila nasce vazia

---

```c
typedef struct {
    uint8_t comando;
    int32_t valor;
} Mensagem;

QueueHandle_t fila = xQueueCreate(8, sizeof(Mensagem));
if (fila == NULL) {
    ESP_LOGE(TAG, "sem memória para a fila");
    return;
}
```

---

**Escolhendo o tamanho**

- A fila precisa aguentar o pico de itens que chegam enquanto o consumidor está ocupado

- Pequena demais, o `xQueueSend` espera ou falha e dados se perdem. Grande demais, desperdiça heap

- Itens grandes multiplicam a memória. Uma fila de 10 itens de 1 KB ocupa 10 KB, nesse caso compensa enviar ponteiros (ver `../queues.md`)

> Crie a fila antes das tasks e das ISRs que usam ela. Uma task que chama `xQueueSend` com um handle ainda `NULL` aborta o chip
