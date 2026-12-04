**esp_chip_info**

> `esp_chip_info.h` — componente `esp_hw_support`

O `esp_chip_info` preenche uma struct com o modelo do chip, a quantidade de núcleos, a revisão do silício e os recursos disponíveis, como Wi-Fi, Bluetooth e flash embutida

```c
#include "esp_chip_info.h"

void esp_chip_info(esp_chip_info_t *out_info);
```

- `out_info`: ponteiro para a struct que vai receber as informações

```c
typedef struct {
    esp_chip_model_t model;   // CHIP_ESP32, CHIP_ESP32S3, CHIP_ESP32C3...
    uint32_t features;        // bits CHIP_FEATURE_...
    uint16_t revision;        // revisão no formato MXX, 301 é a v3.1
    uint8_t cores;            // quantidade de núcleos
} esp_chip_info_t;
```

---

> Não devolve nada

| Bit em `features` | Significa |
|-------------------|-----------|
| `CHIP_FEATURE_WIFI_BGN` | tem Wi-Fi 2.4 GHz |
| `CHIP_FEATURE_BT` | tem Bluetooth clássico |
| `CHIP_FEATURE_BLE` | tem Bluetooth Low Energy |
| `CHIP_FEATURE_EMB_FLASH` | a flash está dentro do chip |
| `CHIP_FEATURE_EMB_PSRAM` | tem PSRAM dentro do chip |

---

```c
#include "esp_chip_info.h"
#include "esp_flash.h"

esp_chip_info_t chip;
esp_chip_info(&chip);

uint32_t tamanho_flash;
esp_flash_get_size(NULL, &tamanho_flash);

ESP_LOGI(TAG, "%d núcleos, revisão v%d.%d, %s%s, flash de %lu MB",
         chip.cores,
         chip.revision / 100, chip.revision % 100,
         (chip.features & CHIP_FEATURE_WIFI_BGN) ? "Wi-Fi" : "",
         (chip.features & CHIP_FEATURE_BLE) ? " BLE" : "",
         tamanho_flash / (1024 * 1024));
```

```text
I (310) app: 2 núcleos, revisão v3.1, Wi-Fi BLE, flash de 4 MB
```

> Os recursos são testados com `&` porque cada um é um bit do mesmo inteiro (ver `doc/c/types/struct/bit_fields.md`)
