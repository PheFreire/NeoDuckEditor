**Porta serial**

> conexão USB entre o computador e a placa

A porta serial é o caminho pelo qual o computador conversa com o ESP32: o conversor USB serial da placa aparece no sistema como um arquivo em `/dev`, e é por ele que o `idf.py flash` grava o firmware e o `idf.py monitor` lê o que o programa escreve com `printf` e `ESP_LOGx`

---

**Encontrando a porta**

```bash
# macOS
ls /dev/cu.*

# Linux
ls /dev/ttyUSB* /dev/ttyACM*
```

| Conversor da placa | macOS | Linux |
|--------------------|-------|-------|
| CP2102 (Silicon Labs) | `/dev/cu.usbserial-0001` ou `/dev/cu.SLAB_USBtoUART` | `/dev/ttyUSB0` |
| CH340 (WCH) | `/dev/cu.wchusbserial...` ou `/dev/cu.usbserial-...` | `/dev/ttyUSB0` |
| USB nativo (ESP32-S3, C3) | `/dev/cu.usbmodem...` | `/dev/ttyACM0` |

- Rode o `ls` antes e depois de ligar a placa. O nome que aparece só depois é o dela

- No macOS use sempre o `/dev/cu.` e não o `/dev/tty.` do mesmo dispositivo. O `tty.` espera um sinal de linha que a placa não manda e trava a abertura

- Se a porta não aparecer, troque o cabo. Muitos cabos USB só levam energia, sem os fios de dados

---

**Permissão no Linux**

```text
A fatal error occurred: Could not open /dev/ttyUSB0, the port is busy or doesn't exist.
([Errno 13] Permission denied: '/dev/ttyUSB0')
```

```bash
sudo usermod -aG dialout $USER   # adiciona o usuário ao grupo da porta
# saia da sessão e entre de novo para valer
```

---

**Passando a porta para o idf.py**

```bash
idf.py -p /dev/cu.usbserial-0001 flash monitor

# ou uma vez por terminal
export ESPPORT=/dev/cu.usbserial-0001
idf.py flash monitor
```

- Sem `-p` e sem `ESPPORT`, o `idf.py` tenta encontrar a porta sozinho, o que funciona quando só existe uma placa ligada

- O `-b` muda a velocidade da gravação, como `-b 921600`. Velocidades maiores gravam mais rápido, mas falham com cabos ruins

---

**Modo de gravação**

Para gravar, o chip precisa reiniciar com o GPIO 0 em `0`. O conversor USB serial da placa faz isso sozinho, ligando os sinais `DTR` e `RTS` nos pinos `EN` e `GPIO 0`

```text
Connecting........_____....._____
A fatal error occurred: Failed to connect to ESP32: No serial data received.
```

- Segure o botão `BOOT`, rode o `flash` e solte quando aparecer `Writing at 0x...`

- Feche qualquer outro programa com a porta aberta, inclusive outro `idf.py monitor`. Só um programa por vez pode usar a porta

- Algumas placas precisam de um capacitor de 10 uF entre `EN` e `GND` para o reset automático funcionar

> A porta serial é a UART0 do chip, nos pinos `1` (TX) e `3` (RX). Usar esses pinos para outra coisa no firmware quebra o monitor e a gravação (ver `../concepts/pinout.md`)
