**Módulo cartão SD**

> conceito de eletrônica, vale para qualquer placa

O módulo de cartão SD conecta um cartão micro SD ou SD ao microcontrolador pelo barramento SPI, oferecendo gigabytes de armazenamento para registrar dados de sensores, guardar arquivos de configuração e servir páginas web, com o cartão formatado em FAT para que os mesmos arquivos possam ser lidos depois no computador

> O cartão SD é só uma memória de blocos de 512 bytes. O sistema de arquivos FAT, com pastas, nomes e tamanhos de arquivo, é montado em software pelo microcontrolador por cima desses blocos

---

**Barramento SPI**

| Pino do módulo | Função | Sentido |
|----------------|--------|---------|
| `CS` | seleciona o cartão, ativo em nível baixo | microcontrolador para o cartão |
| `SCK` | clock | microcontrolador para o cartão |
| `MOSI` | dados do microcontrolador para o cartão | microcontrolador para o cartão |
| `MISO` | dados do cartão para o microcontrolador | cartão para o microcontrolador |
| `VCC` | alimentação | — |
| `GND` | GND | — |

- O SPI é um barramento de 4 fios onde vários dispositivos compartilham `SCK`, `MOSI` e `MISO`, e cada um tem seu próprio `CS`

- No ESP32, o barramento SPI pode usar quase qualquer pino. Os pinos padrão do VSPI são `GPIO 18` (SCK), `23` (MOSI), `19` (MISO) e `5` (CS)

---

**Tipos de módulo**

| Módulo | Alimentação | Sinais |
|--------|-------------|--------|
| com regulador e conversor de nível (o mais comum) | `5 V` no VCC | aceita `3.3 V` e `5 V` |
| sem componentes, só o soquete | `3.3 V` | `3.3 V` direto |

- O cartão SD trabalha **só** em `3.3 V`. Em módulos sem regulador, `5 V` no VCC queima o cartão

- Os módulos com regulador às vezes funcionam mal com `3.3 V` no VCC, porque o regulador precisa de uma tensão maior na entrada. Alimente com `5 V`

---

**Cartão**

- Use cartões de até `32 GB`, formatados em FAT32 no computador

- Cartões maiores vêm formatados em exFAT, que a configuração padrão do ESP-IDF não monta. Reformate em FAT32 com uma ferramenta própria, já que muitos sistemas não oferecem FAT32 para cartões acima de `32 GB`

- O cartão puxa picos de até `100 mA` durante a escrita. Uma alimentação fraca causa falhas de gravação

---

**Cuidados com os dados**

- Os dados escritos ficam em um buffer na memória até o arquivo ser fechado ou sincronizado. Desligar a placa com um arquivo aberto perde as últimas escritas e pode corromper o sistema de arquivos

- Para registrar dados por muito tempo, abra o arquivo, escreva e feche a cada registro, ou sincronize em intervalos regulares

- Cartões SD têm um limite de escritas por bloco. Juntar várias leituras em memória e gravar de uma vez, a cada minuto por exemplo, prolonga a vida do cartão

> O ESP-IDF monta o cartão como um sistema de arquivos em um caminho como `"/sdcard"`, e depois o acesso é feito com as funções de arquivo da `stdio.h`, como `fopen`, `fprintf` e `fclose` (ver `doc/c/io/fopen.md`). A ligação, a montagem e o uso dos arquivos com o ESP32 estão em `doc/c/iot/esp32/storage/sd-card.md`
