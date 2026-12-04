**Tasks**

> `freertos/task.h` — componente `freertos`

Uma task é uma função do programa que roda como uma linha de execução independente, com pilha própria e uma prioridade, e o FreeRTOS reveza os núcleos entre todas as tasks prontas, fazendo parecer que várias funções rodam ao mesmo tempo, o que no ESP32 de dois núcleos realmente acontece para duas delas

```c
static void tarefa_sensor(void *arg)
{
    while (1) {
        int valor = ler_sensor();
        ESP_LOGI(TAG, "valor: %d", valor);
        vTaskDelay(pdMS_TO_TICKS(1000));
    }
}

void app_main(void)
{
    xTaskCreate(tarefa_sensor, "sensor", 3072, NULL, 5, NULL);
}
```

---

**Regras da função de uma task**

- Recebe um `void *` e devolve `void`: `void tarefa(void *arg)`

- Normalmente é um `while (1)` que nunca termina

- **Nunca** pode chegar no fim da função com `return`. Uma task que termina precisa se apagar com `vTaskDelete(NULL)`, senão o chip aborta

- Precisa bloquear em algum momento, com `vTaskDelay`, `xQueueReceive` ou outra espera, para tasks de prioridade menor conseguirem rodar

---

**Prioridade**

| Prioridade | Quem usa |
|------------|----------|
| `0` | task de ociosidade (IDLE), roda quando nada mais quer rodar |
| `1` | a task `main`, que chama o `app_main` |
| de `2` a `10` | faixa comum para as tasks do programa |
| `18` | task do TCP/IP |
| `22` | task do `esp_timer` |
| `23` | task do Wi-Fi |
| `24` | a maior possível no ESP-IDF |

- Número maior é prioridade maior. A task pronta de maior prioridade sempre ganha o núcleo

- Tasks com a mesma prioridade se revezam a cada tick

- Deixar uma task do programa acima da do Wi-Fi faz o Wi-Fi perder a conexão quando essa task ocupa a CPU

---

**Pilha**

O tamanho da pilha no ESP-IDF é em **bytes**. Valores de partida:

| Task | Pilha sugerida |
|------|----------------|
| simples, sem `printf` | `2048` |
| com `ESP_LOGx` ou `printf` | `3072` a `4096` |
| com `printf` de `float`, JSON, HTTP | `4096` a `8192` |

- Ajuste medindo com `uxTaskGetStackHighWaterMark` e deixando uns 500 bytes de folga (ver `functions/uxTaskGetStackHighWaterMark.md`)

---

**Núcleos**

```text
núcleo 0 (PRO_CPU)  →  Wi-Fi, Bluetooth, TCP/IP, task main
núcleo 1 (APP_CPU)  →  livre para o programa
```

- O `xTaskCreate` deixa a task rodar em qualquer núcleo, escolhido pelo escalonador

- O `xTaskCreatePinnedToCore` fixa a task em um núcleo. Fixar no núcleo `1` uma task pesada evita disputar CPU com o Wi-Fi (ver `functions/xTaskCreatePinnedToCore.md`)

---

**Passando dados para a task**

O `arg` do `xTaskCreate` chega no parâmetro da função. Ele precisa apontar para algo que continue existindo enquanto a task usar:

```c
typedef struct {
    gpio_num_t pino;
    int periodo_ms;
} ConfigPisca;

static void tarefa_pisca(void *arg)
{
    const ConfigPisca *cfg = arg;
    while (1) {
        gpio_set_level(cfg->pino, 1);
        vTaskDelay(pdMS_TO_TICKS(cfg->periodo_ms));
        gpio_set_level(cfg->pino, 0);
        vTaskDelay(pdMS_TO_TICKS(cfg->periodo_ms));
    }
}

// static, para continuar existindo depois que o app_main terminar
static ConfigPisca led_rapido = { GPIO_NUM_2, 100 };
static ConfigPisca led_lento  = { GPIO_NUM_4, 1000 };

void app_main(void)
{
    xTaskCreate(tarefa_pisca, "pisca_rapido", 2048, &led_rapido, 5, NULL);
    xTaskCreate(tarefa_pisca, "pisca_lento",  2048, &led_lento,  5, NULL);
}
```

- A mesma função pode rodar em várias tasks, cada uma com seu `arg` e sua pilha

> Passar o endereço de uma variável local do `app_main` funciona por sorte até o `app_main` terminar. Depois disso a task lê uma pilha liberada (ver `../concepts/app-main.md`)
