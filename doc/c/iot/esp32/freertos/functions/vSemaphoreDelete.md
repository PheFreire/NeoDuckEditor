**vSemaphoreDelete**

> `freertos/semphr.h` — componente `freertos`

O `vSemaphoreDelete` apaga um semáforo ou mutex e libera a memória dele, invalidando o handle

```c
#include "freertos/FreeRTOS.h"
#include "freertos/semphr.h"

void vSemaphoreDelete(SemaphoreHandle_t xSemaphore);
```

- `xSemaphore`: o handle do semáforo ou mutex

---

> Não devolve nada

> Nenhuma task pode estar bloqueada esperando o semáforo nesse momento, e nenhuma task pode estar segurando o mutex

---

```c
vSemaphoreDelete(mutex);
mutex = NULL;
```

> Como as filas, a maioria dos semáforos e mutex vive durante todo o programa. O `vSemaphoreDelete` só aparece junto com recursos criados e destruídos durante a execução
