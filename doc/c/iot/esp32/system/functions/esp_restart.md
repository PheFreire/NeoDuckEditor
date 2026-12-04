**esp_restart**

> `esp_system.h` — componente `esp_system`

O `esp_restart` reinicia o chip pelo programa, parando todas as tasks e passando pelo boot inteiro de novo, como depois de apertar o botão de reset, mas mantendo a memória RTC

```c
#include "esp_system.h"

void esp_restart(void);
```

---

> Não devolve. Nenhuma linha depois dele é executada

> O próximo `esp_reset_reason` devolve `ESP_RST_SW`

> Os valores da NVS e as variáveis `RTC_DATA_ATTR` são mantidos. O resto da RAM volta ao início

---

```c
// aplica uma configuração nova que só é lida no boot
nvs_set_i32(nvs, "modo", novo_modo);
nvs_commit(nvs);

ESP_LOGI(TAG, "reiniciando para aplicar o modo %d", novo_modo);
vTaskDelay(pdMS_TO_TICKS(100));   // dá tempo do log sair pela UART
esp_restart();
```

> Reiniciar não resolve a causa de um erro. Um firmware que se reinicia sozinho a cada falha esconde o problema, e se a falha acontecer logo no início ele entra em boot loop
