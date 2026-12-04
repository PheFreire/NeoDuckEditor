**Memória**

> conceito do ESP32, vale para todo o ESP-IDF

O ESP32 tem pouca memória e nenhuma memória virtual, então o firmware precisa saber onde cada coisa fica: o código roda da flash através de um cache ou da IRAM, as variáveis ficam na DRAM, o `malloc` usa o que sobra da DRAM como heap e cada task tem uma pilha própria alocada nessa mesma heap

---

```text
flash externa (4 MB)
├── bootloader e tabela de partições
├── firmware  →  código (.text) e constantes (.rodata), lidos pelo cache
└── nvs       →  valores guardados pelo programa

SRAM interna (520 KB)
├── IRAM  →  código que precisa rodar sem a flash, como ISRs
├── DRAM  →  variáveis globais e static (.data e .bss)
│         →  heap, com as pilhas das tasks, filas e o malloc
└── RTC   →  8 KB que sobrevivem ao deep sleep
```

| Região | O que guarda | Atributo para colocar algo lá |
|--------|--------------|-------------------------------|
| flash | código e constantes | padrão para funções e `const` |
| IRAM | código que roda com a flash ocupada | `IRAM_ATTR` |
| DRAM | variáveis | padrão para globais e `static` |
| RTC | variáveis que sobrevivem ao deep sleep | `RTC_DATA_ATTR` |

---

**Heap**

- Depois do boot sobram cerca de 300 KB de heap livres, e o Wi-Fi sozinho usa perto de 50 KB quando é iniciado

- O `malloc` e o `free` funcionam como em qualquer programa C (ver `doc/c/memory/malloc.md`)

- O `esp_get_free_heap_size` mostra quanto está livre agora, e o `esp_get_minimum_free_heap_size` o menor valor desde o boot, que é o número que importa para saber se a memória está perto de acabar (ver `../system/functions/esp_get_free_heap_size.md`)

```c
ESP_LOGI(TAG, "heap livre: %lu, mínimo: %lu",
         esp_get_free_heap_size(), esp_get_minimum_free_heap_size());
```

> O firmware de um microcontrolador roda por meses sem reiniciar. Um vazamento de 100 bytes por minuto, invisível em um teste rápido, acaba com a heap em poucos dias. Acompanhe o mínimo da heap em testes longos

---

**Pilha das tasks**

Cada task tem a sua pilha, com o tamanho escolhido no `xTaskCreate`, em bytes. Ela guarda as variáveis locais e as chamadas de função da task:

- Pilha grande demais desperdiça heap, que é dividida com todo o resto

- Pilha pequena demais estoura, e o FreeRTOS reinicia o chip com `***ERROR*** A stack overflow in task ... has been detected`

- Arrays grandes como variáveis locais, `printf` com `float` e funções recursivas são o que mais consome pilha

- O `uxTaskGetStackHighWaterMark` diz quantos bytes da pilha nunca foram usados, o que permite ajustar o tamanho (ver `../freertos/functions/uxTaskGetStackHighWaterMark.md`)

```c
// errado, 8 KB de array local em uma task com 4 KB de pilha
static void tarefa(void *arg)
{
    uint8_t buffer[8192];
    // ...
}

// certo, o buffer grande vai para a heap ou fica static
static uint8_t buffer[8192];
```

---

**IRAM e cache da flash**

O código normal roda direto da flash, através de um cache. Enquanto a flash está sendo escrita, como em uma gravação na NVS, o cache fica desligado e nenhum código da flash pode rodar

- Uma ISR que precisa rodar mesmo nesse momento precisa estar na IRAM, marcada com `IRAM_ATTR` (ver `../gpio/interrupts.md`)

- A IRAM é pequena. Coloque nela só o que realmente precisa, como funções de interrupção curtas
