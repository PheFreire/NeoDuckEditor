**Notificações**

> `freertos/task.h` — componente `freertos`

A notificação de task é um contador que toda task já tem embutido, permitindo que outra task ou uma ISR incremente esse contador para acordar a task dona, sem criar nenhum objeto extra, o que a torna a forma mais leve e rápida de sinalização do FreeRTOS

```c
static TaskHandle_t handle_processa;

static void tarefa_processa(void *arg)
{
    while (1) {
        ulTaskNotifyTake(pdTRUE, portMAX_DELAY);   // dorme até ser notificada
        processar();
    }
}

static void IRAM_ATTR isr_dado_pronto(void *arg)
{
    BaseType_t acordou = pdFALSE;
    vTaskNotifyGiveFromISR(handle_processa, &acordou);
    if (acordou) {
        portYIELD_FROM_ISR();
    }
}

void app_main(void)
{
    xTaskCreate(tarefa_processa, "processa", 3072, NULL, 6, &handle_processa);
}
```

---

- Quem notifica precisa do `TaskHandle_t` de quem recebe, devolvido no último parâmetro do `xTaskCreate`

- Só a task dona pode esperar a própria notificação. Para vários interessados, use semáforo ou event group

- Não carrega dados além do contador. Para enviar valores, use fila

| Função | O que faz | Ver |
|--------|-----------|-----|
| `xTaskNotifyGive` | incrementa a notificação de uma task | `functions/xTaskNotifyGive.md` |
| `vTaskNotifyGiveFromISR` | o mesmo, de dentro de uma ISR | `functions/xTaskNotifyGive.md` |
| `ulTaskNotifyTake` | espera e consome a notificação | `functions/ulTaskNotifyTake.md` |
