**sdmmc_card_print_info**

> `sdmmc_cmd.h` — componente `sdmmc`

O `sdmmc_card_print_info` imprime em um stream as informações de um cartão SD inicializado, como nome, tipo, velocidade do barramento e capacidade, e é a primeira confirmação de que a ligação e a montagem deram certo

```c
#include "sdmmc_cmd.h"

void sdmmc_card_print_info(FILE *stream, const sdmmc_card_t *card);
```

- `stream`: onde imprimir, normalmente `stdout`, que vai para o monitor serial

- `card`: o ponteiro devolvido pelo `esp_vfs_fat_sdspi_mount`

---

> Não devolve nada

---

```c
sdmmc_card_print_info(stdout, cartao);
```

```text
Name: SD16G
Type: SDHC
Speed: 20.00 MHz (limit: 20.00 MHz)
Size: 14910MB
CSD: ver=2, sector_size=512, capacity=30535680 read_bl_len=9
SSR: bus_width=1
```

| Linha | O que mostra |
|-------|--------------|
| `Name` | o nome gravado pelo fabricante no cartão |
| `Type` | `SDSC` até 2 GB, `SDHC` até 32 GB, `SDXC` acima |
| `Speed` | a velocidade usada e o limite pedido no `max_freq_khz` |
| `Size` | a capacidade real em MB |

> O formato exato das linhas muda entre versões do ESP-IDF. Para usar os valores no código, leia os campos do `sdmmc_card_t`, como `card->csd.capacity` e `card->csd.sector_size`
