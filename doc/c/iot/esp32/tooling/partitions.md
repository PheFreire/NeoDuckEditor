**Partições**

> tabela de partições do ESP-IDF, gravada na flash em `0x8000`

A tabela de partições divide a flash da placa em regiões com nome, tipo, posição e tamanho, dizendo ao bootloader onde está o firmware e aos componentes onde ficam os dados, como a NVS usada pelo Wi-Fi e pelo programa para guardar valores entre reinícios

---

**Tabela padrão**

O projeto novo usa a tabela `Single factory app, no OTA`:

```text
# Name,   Type, SubType, Offset,  Size
nvs,      data, nvs,     0x9000,  0x6000
phy_init, data, phy,     0xf000,  0x1000
factory,  app,  factory, 0x10000, 1M
```

| Partição | O que guarda |
|----------|--------------|
| `nvs` | valores do programa e as credenciais do Wi-Fi, 24 KB (ver `../nvs/nvs.md`) |
| `phy_init` | dados de calibração do rádio |
| `factory` | o firmware, com até 1 MB |

- Antes de `0x8000` fica o bootloader, gravado em `0x1000` no ESP32 clássico

- Com a tabela padrão, um firmware maior que 1 MB não grava. O `idf.py build` avisa com `app partition is too small`

---

**Tabela própria**

Para mais espaço de firmware ou de NVS, crie um `partitions.csv` na raiz do projeto e escolha `Custom partition table CSV` no `menuconfig`, em `Partition Table`:

```text
# Name,   Type, SubType, Offset,  Size
nvs,      data, nvs,     0x9000,  0x6000
phy_init, data, phy,     0xf000,  0x1000
factory,  app,  factory, 0x10000, 3M
```

```text
# sdkconfig.defaults
CONFIG_PARTITION_TABLE_CUSTOM=y
CONFIG_PARTITION_TABLE_CUSTOM_FILENAME="partitions.csv"
CONFIG_ESPTOOLPY_FLASHSIZE_4MB=y
```

- A soma das partições precisa caber na flash. Com 3 MB de firmware, o `Flash size` precisa ser pelo menos `4MB`

- Partições de app precisam começar em um endereço múltiplo de `0x10000`

---

**Partições para OTA**

Para atualizar o firmware pelo Wi-Fi (OTA), a flash precisa de duas partições de app. O firmware novo é gravado na que não está rodando, e o próximo boot troca para ela:

```text
# Name,   Type, SubType, Offset,  Size
nvs,      data, nvs,     0x9000,  0x4000
otadata,  data, ota,     0xd000,  0x2000
phy_init, data, phy,     0xf000,  0x1000
ota_0,    app,  ota_0,   0x10000, 1M
ota_1,    app,  ota_1,   0x110000, 1M
```

- A `otadata` guarda qual das duas partições está ativa

- O `menuconfig` já tem a opção `Factory app, two OTA definitions` com uma tabela pronta nesse formato

```bash
idf.py partition-table      # mostra a tabela que vai ser usada
```
