**esp_get_free_heap_size**

> `esp_system.h` — componente `esp_system`

O `esp_get_free_heap_size` devolve quantos bytes da heap estão livres naquele momento, a memória disponível para `malloc`, novas tasks, filas e para os componentes que alocam memória, como o Wi-Fi

```c
#include "esp_system.h"

uint32_t esp_get_free_heap_size(void);
```

---

> Devolve a quantidade de bytes livres, somando todas as regiões de heap

> O valor livre não é todo utilizável em um único bloco. Uma heap fragmentada pode ter 100 KB livres e falhar em um `malloc` de 20 KB

---

```c
ESP_LOGI(TAG, "heap antes do Wi-Fi: %lu", esp_get_free_heap_size());
iniciar_wifi();
ESP_LOGI(TAG, "heap depois do Wi-Fi: %lu", esp_get_free_heap_size());
```

```text
I (320) app: heap antes do Wi-Fi: 298000
I (850) app: heap depois do Wi-Fi: 241000
```

---

**Procurando vazamentos**

Medindo a heap sempre no mesmo ponto de um ciclo, um valor que só cai indica memória alocada e nunca liberada:

```c
while (1) {
    enviar_leitura();
    ESP_LOGI(TAG, "heap: %lu", esp_get_free_heap_size());
    vTaskDelay(pdMS_TO_TICKS(10000));
}
```

> O maior bloco que pode ser alocado de uma vez é dado por `heap_caps_get_largest_free_block(MALLOC_CAP_DEFAULT)`, da `esp_heap_caps.h`. Para saber o pior momento desde o boot, use o `esp_get_minimum_free_heap_size` (ver `esp_get_minimum_free_heap_size.md`)
