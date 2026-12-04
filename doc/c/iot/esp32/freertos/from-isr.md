**Uso em ISR**

> `freertos/FreeRTOS.h` — componente `freertos`

Uma ISR, a função chamada por uma interrupção de hardware, não pode bloquear, então ela não pode usar as funções normais do FreeRTOS que esperam e precisa usar as versões terminadas em `FromISR`, que nunca esperam e avisam se acordaram uma task mais importante do que a que foi interrompida

---

| Função normal | Versão para ISR |
|---------------|-----------------|
| `xQueueSend` | `xQueueSendFromISR` |
| `xQueueReceive` | `xQueueReceiveFromISR` |
| `xSemaphoreGive` | `xSemaphoreGiveFromISR` |
| `xTaskNotifyGive` | `vTaskNotifyGiveFromISR` |
| `xEventGroupSetBits` | `xEventGroupSetBitsFromISR` |
| `xTaskGetTickCount` | `xTaskGetTickCountFromISR` |

- Mutex não tem versão para ISR. Uma ISR nunca pode esperar um recurso preso

---

**O parâmetro acordou**

```c
static void IRAM_ATTR minha_isr(void *arg)
{
    BaseType_t acordou = pdFALSE;           // começa em falso

    xQueueSendFromISR(fila, &dado, &acordou);   // vira pdTRUE se acordou uma task mais prioritária

    if (acordou) {
        portYIELD_FROM_ISR();               // troca de task logo ao sair da ISR
    }
}
```

- Sem o `portYIELD_FROM_ISR`, a task acordada só roda no próximo tick, até 10 ms depois

- Com ele, a task acordada roda assim que a ISR termina

- Passar `NULL` no lugar de `&acordou` é permitido, com a mesma demora do caso sem `portYIELD_FROM_ISR`

---

**Regras de uma ISR**

- Curta: só lê o que precisa e avisa uma task, que faz o trabalho de verdade

- Marcada com `IRAM_ATTR`, para rodar mesmo com o cache da flash desligado

- Sem `ESP_LOGx`, `printf`, `malloc`, `vTaskDelay` ou qualquer função que possa esperar

- Variáveis compartilhadas com tasks precisam ser `volatile`

> As ISRs de GPIO, com o `gpio_isr_handler_add`, são o caso mais comum no ESP-IDF (ver `../gpio/interrupts.md`)
