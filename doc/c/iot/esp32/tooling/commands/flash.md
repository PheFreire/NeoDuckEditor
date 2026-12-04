**idf.py flash**

> ferramenta de linha de comando, vem com o ESP-IDF

O `idf.py flash` grava o bootloader, a tabela de partições e o firmware na flash da placa pela porta serial, compilando antes o que estiver desatualizado e reiniciando o chip no final para o novo firmware começar a rodar

```bash
idf.py -p PORTA [-b VELOCIDADE] flash
```

- `-p PORTA`: a porta serial da placa, como `/dev/cu.usbserial-0001` (ver `../serial-port.md`)

- `-b VELOCIDADE`: velocidade da gravação em baud. Padrão `460800`

---

```bash
idf.py -p /dev/cu.usbserial-0001 flash
```

```text
Serial port /dev/cu.usbserial-0001
Connecting....
Chip is ESP32-D0WD-V3 (revision v3.1)
Features: WiFi, BT, Dual Core, 240MHz, VRef calibration in efuse, Coding Scheme None
MAC: 24:6f:28:aa:bb:cc
...
Writing at 0x00010000... (100 %)
Wrote 177392 bytes (93017 compressed) at 0x00010000 in 2.5 seconds
Hash of data verified.
Hard resetting via RTS pin...
```

- O `Chip is` e o `Features` confirmam o chip e quantos núcleos ele tem

- O `Hard resetting` reinicia a placa, e o firmware novo começa a rodar logo depois

---

**Variações**

```bash
idf.py -p PORTA app-flash        # grava só o firmware, mais rápido que o flash completo
idf.py -p PORTA flash monitor    # grava e já abre o monitor
```

- O `app-flash` serve para quando só o código mudou. Depois de mudar a tabela de partições ou o bootloader, use o `flash` completo

> O `flash` não apaga a NVS. Valores gravados pelo programa e as credenciais do Wi-Fi continuam lá depois de gravar um firmware novo. Para começar do zero, use `erase-flash` antes (ver `erase-flash.md`)
