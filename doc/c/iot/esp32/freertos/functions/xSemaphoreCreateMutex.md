**xSemaphoreCreateMutex**

> `freertos/semphr.h` — componente `freertos`

O `xSemaphoreCreateMutex` cria um mutex, um semáforo especial para exclusão mútua que nasce livre, só pode ser devolvido pela task que o pegou e sobe temporariamente a prioridade de quem o segura quando uma task mais importante está esperando

```c
#include "freertos/FreeRTOS.h"
#include "freertos/semphr.h"

SemaphoreHandle_t xSemaphoreCreateMutex(void);
```

---

> Devolve o handle do mutex, ou `NULL` se faltou memória

> O mutex nasce livre. O primeiro `xSemaphoreTake` consegue pegar na hora

> Não pode ser usado em ISR

---

```c
static SemaphoreHandle_t mutex_i2c;

void app_main(void)
{
    mutex_i2c = xSemaphoreCreateMutex();
    configASSERT(mutex_i2c);   // aborta com mensagem se for NULL

    xTaskCreate(tarefa_temperatura, "temp", 3072, NULL, 5, NULL);
    xTaskCreate(tarefa_display, "display", 3072, NULL, 4, NULL);
}

// as duas tasks usam o mesmo barramento I2C, uma de cada vez
static void ler_temperatura(void)
{
    xSemaphoreTake(mutex_i2c, portMAX_DELAY);
    i2c_master_transmit_receive(sensor, &reg, 1, dados, 2, 100);
    xSemaphoreGive(mutex_i2c);
}
```

> Uma task que precisa pegar o mesmo mutex de novo antes de devolver, como em funções que chamam outras que também travam, precisa do `xSemaphoreCreateRecursiveMutex`, com o `xSemaphoreTakeRecursive` e o `xSemaphoreGiveRecursive`. Com o mutex comum, ela trava esperando por ela mesma
