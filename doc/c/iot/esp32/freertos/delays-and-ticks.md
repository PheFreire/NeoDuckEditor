**Delays e ticks**

> `freertos/task.h` — componente `freertos`

O FreeRTOS mede o tempo em ticks, batidas de um relógio interno que por padrão acontecem 100 vezes por segundo, e toda espera, seja um `vTaskDelay` ou o tempo limite de uma fila, é contada em ticks, por isso os milissegundos precisam ser convertidos com `pdMS_TO_TICKS`

---

| Item | Valor padrão |
|------|--------------|
| `CONFIG_FREERTOS_HZ` | `100` ticks por segundo |
| duração de um tick | `10 ms` |
| `portTICK_PERIOD_MS` | `10` |
| `pdMS_TO_TICKS(500)` | `50` ticks |
| `pdMS_TO_TICKS(5)` | `0` ticks |

- Toda espera é arredondada para ticks inteiros. Um `vTaskDelay(pdMS_TO_TICKS(5))` vira `0` ticks e não espera nada

- O `CONFIG_FREERTOS_HZ` pode subir até `1000` no `menuconfig`, deixando o tick de `1 ms` ao custo de mais trabalho do escalonador

---

**Valores especiais de espera**

| Valor | Significa |
|-------|-----------|
| `0` | não espera, tenta uma vez e devolve na hora |
| `pdMS_TO_TICKS(ms)` | espera até esse tempo |
| `portMAX_DELAY` | espera para sempre |

```c
xQueueReceive(fila, &dado, 0);                    // pega se tiver, senão segue
xQueueReceive(fila, &dado, pdMS_TO_TICKS(100));   // espera até 100 ms
xQueueReceive(fila, &dado, portMAX_DELAY);        // espera até chegar
```

---

**vTaskDelay ou xTaskDelayUntil**

```c
// vTaskDelay: espera 1000 ms depois de terminar o trabalho
while (1) {
    ler_sensor();                         // demora 30 ms
    vTaskDelay(pdMS_TO_TICKS(1000));      // ciclo real de 1030 ms
}

// xTaskDelayUntil: acorda a cada 1000 ms exatos, descontando o trabalho
TickType_t ultimo = xTaskGetTickCount();
while (1) {
    ler_sensor();                                 // demora 30 ms
    xTaskDelayUntil(&ultimo, pdMS_TO_TICKS(1000)); // ciclo real de 1000 ms
}
```

```text
vTaskDelay       |trabalho|──── 1000 ms ────|trabalho|──── 1000 ms ────|   deriva a cada ciclo
xTaskDelayUntil  |trabalho|───── 970 ms ────|trabalho|───── 970 ms ────|   ciclo fixo
```

- Para um ritmo fixo, como amostrar um sensor ou controlar um motor, use o `xTaskDelayUntil` (ver `functions/xTaskDelayUntil.md`)

> Para esperas menores que um tick, como os poucos microssegundos que um sensor pede entre comandos, use o `esp_rom_delay_us` da `esp_rom_sys.h`. Ele ocupa a CPU durante a espera, então só serve para tempos muito curtos
