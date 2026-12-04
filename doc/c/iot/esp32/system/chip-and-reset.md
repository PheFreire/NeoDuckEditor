**Chip e reinício**

> `esp_system.h`, `esp_chip_info.h` — componente `esp_system`

O ESP-IDF tem funções para perguntar ao chip quem ele é, quanto de memória está livre, por que ele reiniciou da última vez e para reiniciá-lo pelo programa, informações que normalmente aparecem no log de início do firmware para ajudar a diagnosticar problemas em campo

```c
#include "esp_system.h"
#include "esp_chip_info.h"

void app_main(void)
{
    esp_chip_info_t chip;
    esp_chip_info(&chip);

    ESP_LOGI(TAG, "%d núcleos, revisão %d", chip.cores, chip.revision);
    ESP_LOGI(TAG, "motivo do reset: %d", esp_reset_reason());
    ESP_LOGI(TAG, "heap livre: %lu, mínimo: %lu",
             esp_get_free_heap_size(), esp_get_minimum_free_heap_size());
}
```

| Função | Devolve | Ver |
|--------|---------|-----|
| `esp_chip_info` | modelo, núcleos, revisão e recursos do chip | `functions/esp_chip_info.md` |
| `esp_get_free_heap_size` | heap livre agora | `functions/esp_get_free_heap_size.md` |
| `esp_get_minimum_free_heap_size` | menor heap livre desde o boot | `functions/esp_get_minimum_free_heap_size.md` |
| `esp_reset_reason` | por que o chip reiniciou | `functions/esp_reset_reason.md` |
| `esp_restart` | não devolve, reinicia o chip | `functions/esp_restart.md` |
