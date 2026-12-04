**gpio_install_isr_service**

> `driver/gpio.h` — componente `esp_driver_gpio`

O `gpio_install_isr_service` instala o serviço de interrupções por pino do driver de GPIO, uma ISR única do ESP-IDF que descobre qual pino disparou e chama a função registrada para ele com `gpio_isr_handler_add`

```c
#include "driver/gpio.h"

esp_err_t gpio_install_isr_service(int intr_alloc_flags);
```

- `intr_alloc_flags`: opções de alocação da interrupção, combinadas com `|`. `0` para o padrão

---

> Devolve `ESP_OK`, `ESP_ERR_NO_MEM`, `ESP_ERR_NOT_FOUND` se não houver interrupção livre, ou `ESP_ERR_INVALID_STATE` se o serviço já estiver instalado

> Precisa ser chamado uma vez só no programa, antes de qualquer `gpio_isr_handler_add`

> A interrupção fica no núcleo da task que chamou. Os handlers de todos os pinos rodam nesse núcleo

---

```c
ESP_ERROR_CHECK(gpio_install_isr_service(0));
ESP_ERROR_CHECK(gpio_isr_handler_add(GPIO_NUM_0, isr_botao, NULL));
ESP_ERROR_CHECK(gpio_isr_handler_add(GPIO_NUM_4, isr_sensor, NULL));
```

---

**Instalado por mais de um módulo**

Quando dois módulos do programa precisam de interrupção de GPIO e cada um chama o `gpio_install_isr_service`, o segundo recebe `ESP_ERR_INVALID_STATE`. Esse erro é seguro de ignorar:

```c
esp_err_t err = gpio_install_isr_service(0);
if (err != ESP_OK && err != ESP_ERR_INVALID_STATE) {
    ESP_ERROR_CHECK(err);   // só aborta em erro de verdade
}
```

> A flag `ESP_INTR_FLAG_IRAM` deixa a interrupção ativa mesmo com o cache da flash desligado. Com ela, todas as funções registradas no `gpio_isr_handler_add` e tudo que elas chamam precisam estar na IRAM
