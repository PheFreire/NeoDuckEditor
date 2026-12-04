**gpio_isr_handler_remove**

> `driver/gpio.h` — componente `esp_driver_gpio`

O `gpio_isr_handler_remove` desliga a função de interrupção de um pino e desativa a interrupção dele, fazendo as mudanças de nível naquele pino deixarem de chamar a ISR

```c
#include "driver/gpio.h"

esp_err_t gpio_isr_handler_remove(gpio_num_t gpio_num);
```

- `gpio_num`: o pino

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_STATE` se o serviço não estiver instalado

> Depois dele, os dados apontados pelo `args` podem ser liberados

---

```c
gpio_isr_handler_remove(GPIO_NUM_4);
free(dados_do_sensor);   // a ISR não roda mais, pode liberar
```

> Para desligar todas as interrupções por pino e liberar o serviço, existe o `gpio_uninstall_isr_service`, chamado depois de remover todos os handlers
