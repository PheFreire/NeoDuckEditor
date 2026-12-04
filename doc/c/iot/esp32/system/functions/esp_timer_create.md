**esp_timer_create**

> `esp_timer.h` — componente `esp_timer`

O `esp_timer_create` cria um timer de alta resolução parado, ligado a uma função de callback, devolvendo um handle que é usado depois para iniciar, parar e apagar o timer

```c
#include "esp_timer.h"

esp_err_t esp_timer_create(const esp_timer_create_args_t *create_args,
                           esp_timer_handle_t *out_handle);
```

- `create_args`: ponteiro para a struct com o callback e as opções do timer

- `out_handle`: ponteiro onde o handle do timer criado é escrito

```c
typedef struct {
    esp_timer_cb_t callback;                 // void callback(void *arg)
    void *arg;                               // passado para o callback
    esp_timer_dispatch_t dispatch_method;    // ESP_TIMER_TASK, o padrão
    const char *name;                        // aparece no esp_timer_dump
    bool skip_unhandled_events;              // para periódicos, pula disparos atrasados
} esp_timer_create_args_t;
```

---

> Devolve `ESP_OK`, `ESP_ERR_INVALID_ARG` com callback `NULL`, ou `ESP_ERR_NO_MEM`

> O timer nasce parado. Ele só dispara depois de um `esp_timer_start_once` ou `esp_timer_start_periodic`

> O `create_args` pode ser uma variável local, porque o `esp_timer_create` copia o conteúdo. Já o `arg` precisa continuar existindo enquanto o timer existir

---

```c
static void apagar_led(void *arg)
{
    gpio_num_t pino = (gpio_num_t)(intptr_t)arg;
    gpio_set_level(pino, 0);
}

esp_timer_handle_t timer_led;

const esp_timer_create_args_t args = {
    .callback = apagar_led,
    .arg = (void *)(intptr_t)GPIO_NUM_2,   // um inteiro passado dentro do ponteiro
    .name = "apagar_led",
};
ESP_ERROR_CHECK(esp_timer_create(&args, &timer_led));

gpio_set_level(GPIO_NUM_2, 1);
esp_timer_start_once(timer_led, 300000);   // apaga o LED em 300 ms
```

> Todo timer criado precisa de um `esp_timer_delete` quando não for mais usado. Criar um timer novo a cada uso, sem apagar, vaza memória (ver `esp_timer_delete.md`)
