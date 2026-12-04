**xTaskCreatePinnedToCore**

> `freertos/task.h` — componente `freertos`

O `xTaskCreatePinnedToCore` cria uma task igual ao `xTaskCreate`, mas fixa a task em um núcleo específico do ESP32, impedindo o escalonador de movê-la para o outro

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"

BaseType_t xTaskCreatePinnedToCore(TaskFunction_t pvTaskCode,
                                   const char *const pcName,
                                   const uint32_t usStackDepth,
                                   void *const pvParameters,
                                   UBaseType_t uxPriority,
                                   TaskHandle_t *const pxCreatedTask,
                                   const BaseType_t xCoreID);
```

- Os seis primeiros parâmetros são os mesmos do `xTaskCreate` (ver `xTaskCreate.md`)

- `xCoreID`: `0`, `1` ou `tskNO_AFFINITY` para qualquer núcleo

---

> Devolve `pdPASS` ou `errCOULD_NOT_ALLOCATE_REQUIRED_MEMORY`, como o `xTaskCreate`

> O `xTaskCreate` do ESP-IDF é o próprio `xTaskCreatePinnedToCore` com `tskNO_AFFINITY`

---

```c
// controle de motor no núcleo 1, longe do Wi-Fi que roda no núcleo 0
xTaskCreatePinnedToCore(tarefa_motor, "motor", 4096, NULL, 10, NULL, 1);
```

---

**Quando fixar**

- Tasks com tempo crítico, para não disputar o núcleo `0` com o Wi-Fi e o Bluetooth

- Tasks que usam interrupções registradas nelas. A ISR é instalada no núcleo de quem chamou o `gpio_install_isr_service`

- Código que precisa de dados por núcleo

> Em chips de um núcleo só, como o ESP32-C3, o `xCoreID` precisa ser `0` ou `tskNO_AFFINITY`. Usar `1` faz a criação falhar
