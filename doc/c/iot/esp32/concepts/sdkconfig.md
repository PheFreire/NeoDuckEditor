**sdkconfig**

> conceito do build system do ESP-IDF

O `sdkconfig` é o arquivo na raiz do projeto que guarda todas as opções de configuração do firmware, como a frequência da CPU, o tamanho da pilha da main task, o nível de log, o tamanho da flash e as opções de cada componente, e é editado pelo `idf.py menuconfig` em vez de à mão

---

```text
Kconfig de cada componente  →  define quais opções existem e o valor padrão
         │
idf.py menuconfig           →  você escolhe os valores
         │
sdkconfig                   →  guarda as escolhas, CONFIG_LOG_DEFAULT_LEVEL=3
         │
build/config/sdkconfig.h    →  vira macros C, #define CONFIG_LOG_DEFAULT_LEVEL 3
```

- Toda opção vira uma macro `CONFIG_...` disponível no código depois de incluir qualquer header do ESP-IDF, ou o próprio `sdkconfig.h`

```c
#include "sdkconfig.h"

#if CONFIG_FREERTOS_HZ != 100
#warning "este código assume tick de 10 ms"
#endif

ESP_LOGI(TAG, "pilha da main task: %d", CONFIG_ESP_MAIN_TASK_STACK_SIZE);
```

---

**Opções mais usadas**

| Opção | Onde no menuconfig | Padrão |
|-------|--------------------|--------|
| `CONFIG_ESPTOOLPY_FLASHSIZE` | `Serial flasher config` e `Flash size` | `2MB` |
| `CONFIG_ESP_DEFAULT_CPU_FREQ_MHZ` | `Component config`, `ESP System Settings` | `160` |
| `CONFIG_ESP_MAIN_TASK_STACK_SIZE` | `Component config`, `ESP System Settings` | `3584` |
| `CONFIG_FREERTOS_HZ` | `Component config`, `FreeRTOS`, `Kernel` | `100` |
| `CONFIG_LOG_DEFAULT_LEVEL` | `Component config`, `Log` | `Info` |
| `CONFIG_ESP_TASK_WDT_TIMEOUT_S` | `Component config`, `ESP System Settings` | `5` |
| `CONFIG_PARTITION_TABLE_TYPE` | `Partition Table` | `Single factory app` |

- O tamanho da flash padrão é `2MB`, mesmo que a placa tenha `4MB`. Ajuste se o firmware não couber ou para usar a flash toda

---

**sdkconfig.defaults**

O `sdkconfig` é gerado e muda sozinho a cada versão do ESP-IDF. Para versionar as escolhas do projeto, coloque só as que mudaram em um `sdkconfig.defaults`:

```text
# sdkconfig.defaults
CONFIG_ESPTOOLPY_FLASHSIZE_4MB=y
CONFIG_ESP_DEFAULT_CPU_FREQ_MHZ_240=y
CONFIG_LOG_DEFAULT_LEVEL_DEBUG=y
```

- O `sdkconfig.defaults` só é lido quando o `sdkconfig` não existe. Depois de editar ele, apague o `sdkconfig` ou rode `idf.py fullclean` e `idf.py reconfigure`

- O `idf.py save-defconfig` gera o `sdkconfig.defaults` a partir do `sdkconfig` atual, só com o que é diferente do padrão

> Opções do próprio projeto, como o nome da rede Wi-Fi, podem ser criadas com um arquivo `Kconfig.projbuild` dentro de `main/`, e aparecem no `menuconfig` junto com as do ESP-IDF (ver `../tooling/commands/menuconfig.md`)
