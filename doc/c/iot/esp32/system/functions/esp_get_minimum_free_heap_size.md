**esp_get_minimum_free_heap_size**

> `esp_system.h` — componente `esp_system`

O `esp_get_minimum_free_heap_size` devolve o menor valor que a heap livre já teve desde o boot, mostrando o quão perto o firmware chegou de ficar sem memória no momento de maior uso

```c
#include "esp_system.h"

uint32_t esp_get_minimum_free_heap_size(void);
```

---

> Devolve a menor quantidade de bytes livres registrada desde o boot

> O valor só diminui. Liberar memória depois não aumenta ele

---

```c
ESP_LOGI(TAG, "heap agora: %lu, pior momento: %lu",
         esp_get_free_heap_size(), esp_get_minimum_free_heap_size());
```

```text
I (60000) app: heap agora: 240000, pior momento: 18000
```

- No exemplo, a heap livre agora é grande, mas em algum momento sobraram só 18 KB. Esse é o número que diz se o firmware tem margem

> Uma margem confortável é deixar o mínimo acima de 20 a 30 KB depois de testar todas as funções do firmware, inclusive reconexões do Wi-Fi e requisições HTTP, que são os momentos de maior uso
