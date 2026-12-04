**Semáforos e mutex**

> `freertos/semphr.h` — componente `freertos`

Os semáforos do FreeRTOS são objetos que uma task pega com `xSemaphoreTake` e devolve com `xSemaphoreGive`, usados de duas formas diferentes: como mutex, para que só uma task por vez acesse um recurso compartilhado, e como semáforo binário, para uma task ou ISR avisar outra task que algo aconteceu

---

**Mutex**

Protege um recurso que várias tasks usam, como uma variável, um barramento I2C ou um display:

```c
static SemaphoreHandle_t mutex_contador;
static int contador = 0;

static void incrementar(void *arg)
{
    while (1) {
        xSemaphoreTake(mutex_contador, portMAX_DELAY);   // trava
        contador++;                                      // seção crítica
        xSemaphoreGive(mutex_contador);                  // destrava
        vTaskDelay(pdMS_TO_TICKS(10));
    }
}

void app_main(void)
{
    mutex_contador = xSemaphoreCreateMutex();
    xTaskCreate(incrementar, "inc1", 2048, NULL, 5, NULL);
    xTaskCreate(incrementar, "inc2", 2048, NULL, 5, NULL);
}
```

- Quem pegou é quem devolve

- O mutex tem herança de prioridade: se uma task de prioridade alta espera um mutex preso por uma de prioridade baixa, a baixa sobe temporariamente para terminar logo

- Não pode ser usado em ISR

---

**Semáforo binário**

Funciona como uma bandeira de aviso. Ele nasce vazio, quem avisa dá o `Give` e quem espera fica bloqueado no `Take` até o aviso chegar:

```c
static SemaphoreHandle_t sinal_dado_pronto;

static void IRAM_ATTR isr_sensor(void *arg)
{
    BaseType_t acordou = pdFALSE;
    xSemaphoreGiveFromISR(sinal_dado_pronto, &acordou);
    if (acordou) {
        portYIELD_FROM_ISR();
    }
}

static void tarefa_leitura(void *arg)
{
    while (1) {
        xSemaphoreTake(sinal_dado_pronto, portMAX_DELAY);   // dorme até a ISR avisar
        ler_dados_do_sensor();
    }
}
```

| | mutex | semáforo binário |
|-|-------|------------------|
| nasce | livre, pode ser pego | vazio, o primeiro `Take` espera |
| quem dá o `Give` | a mesma task que pegou | qualquer task ou ISR |
| herança de prioridade | sim | não |
| uso | proteger recurso | sinalizar evento |

> Para avisar uma task específica, a notificação faz o mesmo que o semáforo binário com menos memória e mais rápido (ver `notifications.md`)
