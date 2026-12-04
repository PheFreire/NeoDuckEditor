**vQueueDelete**

> `freertos/queue.h` — componente `freertos`

O `vQueueDelete` apaga uma fila e libera a memória dos itens e da estrutura de controle, descartando qualquer item que ainda estivesse dentro dela

```c
#include "freertos/FreeRTOS.h"
#include "freertos/queue.h"

void vQueueDelete(QueueHandle_t xQueue);
```

- `xQueue`: o handle da fila

---

> Não devolve nada

> Itens que ainda estavam na fila são perdidos. Se forem ponteiros para memória alocada, essa memória vaza

> Nenhuma task ou ISR pode estar usando a fila nesse momento. Uma task bloqueada nela causa comportamento indefinido

---

```c
// esvazia liberando o que cada item aponta, depois apaga a fila
char *msg;
while (xQueueReceive(fila, &msg, 0) == pdTRUE) {
    free(msg);
}
vQueueDelete(fila);
fila = NULL;
```

> A maioria das filas existe durante todo o programa e nunca é apagada. O `vQueueDelete` serve para filas criadas junto com tasks temporárias
