**gpio_isr_handler_add**

> `driver/gpio.h` — componente `esp_driver_gpio`

O `gpio_isr_handler_add` liga uma função do programa a um pino, para que ela seja chamada como ISR toda vez que o pino disparar a interrupção configurada no `intr_type`

```c
#include "driver/gpio.h"

esp_err_t gpio_isr_handler_add(gpio_num_t gpio_num, gpio_isr_t isr_handler, void *args);
```

- `gpio_num`: o pino

- `isr_handler`: a função, no formato `void funcao(void *arg)`, marcada com `IRAM_ATTR`

- `args`: ponteiro entregue no `arg` da função

---

> Devolve `ESP_OK`, ou `ESP_ERR_INVALID_STATE` se o `gpio_install_isr_service` não foi chamado antes

> Liga também a interrupção do pino. Ela começa a disparar logo depois da chamada, conforme o `intr_type`

> Chamar de novo para o mesmo pino troca a função

---

```c
typedef struct {
    gpio_num_t pino;
    volatile uint32_t pulsos;
} Contador;

static Contador hidrometro = { .pino = GPIO_NUM_4 };

static void IRAM_ATTR contar_pulso(void *arg)
{
    Contador *c = arg;
    c->pulsos++;
}

gpio_isr_handler_add(hidrometro.pino, contar_pulso, &hidrometro);

// em uma task
ESP_LOGI(TAG, "pulsos: %lu", hidrometro.pulsos);
```

- O `args` permite que uma função atenda vários pinos, cada um com seus dados

- O que o `args` aponta precisa existir enquanto a ISR estiver registrada, normalmente uma variável `static` ou global

> Uma variável alterada na ISR e lida em uma task precisa ser `volatile`. Sem ela, o compilador pode guardar o valor em um registrador e a task nunca vê a mudança
