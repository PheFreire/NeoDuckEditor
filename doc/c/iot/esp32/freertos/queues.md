**Filas**

> `freertos/queue.h` — componente `freertos`

Uma fila é um buffer de tamanho fixo que guarda cópias de itens na ordem em que foram enviados, onde uma ou mais tasks ou ISRs colocam dados com `xQueueSend` e outras tasks retiram com `xQueueReceive`, esperando bloqueadas quando a fila está vazia, sem gastar CPU e sem precisar de mutex

```text
produtores                   fila (5 itens de 8 bytes)             consumidor
task sensor   ─ xQueueSend ─►  [ item ][ item ][     ][     ][     ]  ─ xQueueReceive ─►  task envio
ISR botão     ─ FromISR ────►
```

---

```c
typedef struct {
    int canal;
    int valor_mv;
} Leitura;

static QueueHandle_t fila_leituras;

static void tarefa_sensor(void *arg)
{
    while (1) {
        Leitura l = { .canal = 6, .valor_mv = ler_mv() };
        xQueueSend(fila_leituras, &l, pdMS_TO_TICKS(100));   // copia l para dentro da fila
        vTaskDelay(pdMS_TO_TICKS(500));
    }
}

static void tarefa_envio(void *arg)
{
    Leitura l;
    while (1) {
        if (xQueueReceive(fila_leituras, &l, portMAX_DELAY) == pdTRUE) {
            ESP_LOGI(TAG, "canal %d: %d mV", l.canal, l.valor_mv);
        }
    }
}

void app_main(void)
{
    fila_leituras = xQueueCreate(5, sizeof(Leitura));
    xTaskCreate(tarefa_sensor, "sensor", 3072, NULL, 5, NULL);
    xTaskCreate(tarefa_envio, "envio", 3072, NULL, 4, NULL);
}
```

---

**Cópia, e não referência**

- A fila copia o item inteiro na entrada e na saída. Depois do `xQueueSend`, a variável original pode ser reutilizada

- Para dados grandes, como um buffer de 1 KB, envie um ponteiro para memória alocada em vez do buffer. A fila copia só o ponteiro, e quem recebe fica responsável pelo `free`

```c
fila = xQueueCreate(4, sizeof(char *));   // itens do tamanho de um ponteiro

char *msg = malloc(256);
snprintf(msg, 256, "...");
xQueueSend(fila, &msg, portMAX_DELAY);    // &msg, o endereço do ponteiro

char *recebida;
xQueueReceive(fila, &recebida, portMAX_DELAY);
// usa recebida
free(recebida);
```

---

**Fila cheia e fila vazia**

| Situação | `xQueueSend` | `xQueueReceive` |
|----------|--------------|-----------------|
| com espaço ou com item | devolve `pdTRUE` na hora | devolve `pdTRUE` na hora |
| cheia ou vazia, espera `0` | devolve `errQUEUE_FULL` na hora | devolve `pdFALSE` na hora |
| cheia ou vazia, com espera | bloqueia até abrir espaço ou o tempo acabar | bloqueia até chegar item ou o tempo acabar |

> O tempo limite do `xQueueReceive` também serve como timer. Uma task que espera um comando por até 500 ms e, se nada chegar, faz o trabalho periódico, junta as duas coisas em um só loop, como na implementação base do `../summary.md`
