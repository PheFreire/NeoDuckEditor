**storage**

> `esp_vfs_fat.h` — componente `fatfs`

O armazenamento de arquivos no ESP32 passa pelo VFS (virtual file system), uma camada do ESP-IDF que liga um caminho como `"/sdcard"` a um sistema de arquivos montado, de forma que depois da montagem o programa usa as funções comuns da `stdio.h`, como `fopen`, `fprintf` e `fclose`, igual a um programa C rodando em um computador

> Não existe disco nem sistema operacional. O VFS é uma tabela de prefixos de caminho: um `fopen("/sdcard/dados.csv", "a")` encontra o prefixo `/sdcard` na tabela e repassa a chamada para o FAT montado no cartão SD, que lê e escreve os setores pelo SPI

---

**Conteúdo**

| Assunto | Ver |
|---------|-----|
| ligar e montar o cartão SD pelo SPI | `sd-card.md` |
| ler, escrever, listar e apagar arquivos depois de montado | `files.md` |
| o barramento SPI por baixo | `../spi/spi.md` |
| o módulo e o cartão do lado do hardware | `doc/c/iot/hardware/modules/sd-card.md` |

- Cada função tem sua nota em `functions/`

---

**Onde guardar cada coisa**

| Opção | Tamanho | Uso | Ver |
|-------|---------|-----|-----|
| NVS | alguns KB | configurações, contadores, senhas de Wi-Fi | `../nvs/nvs.md` |
| FAT na flash interna | centenas de KB a poucos MB | arquivos pequenos que não saem da placa | partição `fat` no `partitions.csv` |
| cartão SD com FAT | gigabytes | registro de dados, arquivos lidos depois no computador | `sd-card.md` |

- A NVS guarda pares de chave e valor, e não arquivos. Para poucos valores ela é mais simples e mais segura contra quedas de energia

- O cartão SD é a escolha quando os dados são muitos ou precisam ser tirados da placa e abertos no computador

---

**Camadas**

```text
fopen, fprintf, fread, fclose        stdio.h, o código do programa
        │
VFS                                  escolhe o sistema de arquivos pelo prefixo "/sdcard"
        │
FatFs                                pastas, nomes, tabela de alocação
        │
driver sdmmc e sdspi                 comandos do cartão SD
        │
SPI                                  bytes no barramento
        │
cartão SD
```

- Uma única chamada, o `esp_vfs_fat_sdspi_mount`, monta todas as camadas de baixo (ver `functions/esp_vfs_fat_sdspi_mount.md`)

---

**Funções**

| Função | O que faz | Ver |
|--------|-----------|-----|
| `esp_vfs_fat_sdspi_mount` | inicia o cartão pelo SPI e monta o FAT em um caminho | `functions/esp_vfs_fat_sdspi_mount.md` |
| `esp_vfs_fat_sdcard_unmount` | desmonta e libera o cartão | `functions/esp_vfs_fat_sdcard_unmount.md` |
| `esp_vfs_fat_info` | espaço total e livre | `functions/esp_vfs_fat_info.md` |
| `esp_vfs_fat_sdcard_format` | formata o cartão em FAT | `functions/esp_vfs_fat_sdcard_format.md` |
| `sdmmc_card_print_info` | imprime nome, tipo, velocidade e tamanho do cartão | `functions/sdmmc_card_print_info.md` |

---

**Especificações**

- **Nomes curtos por padrão**: a configuração padrão do FAT no ESP-IDF aceita só nomes no formato 8.3, como `DADOS.CSV`. Nomes longos como `leituras_2026.csv` falham no `fopen` até o suporte ser ativado no `menuconfig` (ver `files.md`)

- **Arquivos abertos ao mesmo tempo**: limitados pelo `max_files` da montagem. Um `fopen` além do limite devolve `NULL`

- **Escritas em buffer**: o `fprintf` escreve na memória, e os dados só vão para o cartão no `fclose`, no `fflush` seguido de `fsync`, ou quando o buffer enche. Desligar a placa antes disso perde os dados

- **Uma task por vez**: o FatFs protege as estruturas internas, mas duas tasks escrevendo no mesmo arquivo misturam as linhas. Concentre a escrita em uma task, recebendo os dados por uma fila

- **Data dos arquivos**: o FAT grava a data de criação e de modificação com a hora do sistema. Sem a hora acertada, por rede ou por RTC, os arquivos aparecem com datas de 1970 ou 1980 (ver `../devices/rtc-ds3231.md`)
