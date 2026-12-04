**devices**

> dispositivos externos — usa os componentes de GPIO, LEDC, ADC, RMT, I2C e UART

Este diretório junta, para cada componente externo comum em projetos com o ESP32, a ligação nos pinos e o código ESP-IDF que o controla, usando os periféricos documentados nos outros diretórios, enquanto a teoria de cada componente, como funciona por dentro, tensões e cuidados de montagem, fica em `doc/c/iot/hardware/`

> Cada nota é um exemplo completo e independente, com o `app_main` e as funções de apoio. Para juntar vários dispositivos no mesmo projeto, copie as funções de cada nota e redistribua os pinos

---

**Conteúdo**

| Dispositivo | Periféricos | Nota | Teoria |
|-------------|-------------|------|--------|
| módulo relé | GPIO | `relay.md` | `hardware/switching/relay.md` |
| carga com MOSFET ou TIP120 | LEDC, ADC | `mosfet-load.md` | `hardware/switching/mosfet.md` |
| motor DC com ponte H | GPIO, LEDC | `h-bridge.md` | `hardware/actuators/h-bridge.md` |
| servo comum e MG996R | LEDC | `servo.md` | `hardware/actuators/servo.md` |
| motor de passo com A4988 | GPIO, RMT | `stepper-a4988.md` | `hardware/actuators/a4988.md` |
| sensor ultrassônico | GPIO, interrupção, `esp_timer` | `ultrasonic.md` | `hardware/sensors/ultrasonic.md` |
| DHT11 e DHT22 | GPIO, RMT | `dht.md` | `hardware/sensors/dht.md` |
| receptor IR de controle remoto | RMT | `ir-receiver.md` | `hardware/sensors/ir-receiver.md` |
| PIR e sensor IR de obstáculo | GPIO, interrupção | `digital-sensors.md` | `hardware/sensors/pir.md` |
| potenciômetro e LDR | ADC | `analog-sensors.md` | `hardware/sensors/ldr.md` |
| display LCD com adaptador I2C | I2C | `lcd-i2c.md` | `hardware/modules/lcd-hd44780.md` |
| RTC DS3231 | I2C, `time.h` | `rtc-ds3231.md` | `hardware/modules/rtc-ds3231.md` |
| Bluetooth HC-05 | UART | `hc05.md` | `hardware/modules/hc05.md` |
| cartão SD | SPI, FAT | `../storage/sd-card.md` | `hardware/modules/sd-card.md` |

- Os caminhos da coluna de teoria são relativos a `doc/c/iot/`

- LED e botões estão em `../gpio/digital-output.md` e `../gpio/digital-input.md`

---

**Pinos usados nos exemplos**

| Dispositivo | Pinos |
|-------------|-------|
| relé | `23` |
| MOSFET | `25` no gate, potenciômetro no `34` |
| ponte H | `26` (IN1), `27` (IN2), `13` (ENA) |
| servo | `18` |
| A4988 | `32` (STEP), `33` (DIR), `14` (EN) |
| ultrassônico | `13` (TRIG), `19` (ECHO, com divisor) |
| DHT | `4` |
| receptor IR | `39` |
| PIR e IR de obstáculo | `26` e `27` |
| potenciômetro e LDR | `34` e `35` |
| LCD e RTC | `21` (SDA), `22` (SCL), no mesmo barramento |
| HC-05 | `16` (RX do ESP32), `17` (TX do ESP32) |
| cartão SD | `18` (SCK), `23` (MOSI), `19` (MISO), `5` (CS) |

- Os exemplos evitam os pinos de boot (`0`, `2`, `5`, `12`, `15`) e os da flash (`6` a `11`). A exceção é o CS do cartão SD no `5`, que fica em alto parado, o nível que esse pino precisa no boot

- Alguns pinos se repetem entre notas diferentes. Em um projeto com vários dispositivos, escolha pinos livres seguindo `../concepts/pinout.md`

- `34` a `39` são só de entrada e não têm pull-up interno

---

**Antes de ligar qualquer dispositivo**

- Confira a tensão de cada saída do módulo. Sinais de `5 V` precisam de divisor ou conversor (ver `doc/c/iot/hardware/basics/level-shifting.md`)

- Motores, servos e relés em quantidade têm fonte própria, com o GND ligado ao do ESP32 (ver `doc/c/iot/hardware/basics/power-supply.md`)

- Cargas acima de `20 mA` passam por transistor ou MOSFET, nunca direto pelo pino

---

**Veja na ordem**

- `doc/c/iot/hardware/summary.md`
- `doc/c/iot/esp32/devices/relay.md`
- `doc/c/iot/esp32/devices/digital-sensors.md`
- `doc/c/iot/esp32/devices/analog-sensors.md`
- `doc/c/iot/esp32/devices/mosfet-load.md`
- `doc/c/iot/esp32/devices/servo.md`
- `doc/c/iot/esp32/devices/h-bridge.md`
- `doc/c/iot/esp32/devices/ultrasonic.md`
- `doc/c/iot/esp32/devices/lcd-i2c.md`
- `doc/c/iot/esp32/devices/rtc-ds3231.md`
- `doc/c/iot/esp32/devices/hc05.md`
- `doc/c/iot/esp32/storage/sd-card.md`
- `doc/c/iot/esp32/rmt/rmt.md`
- `doc/c/iot/esp32/devices/ir-receiver.md`
- `doc/c/iot/esp32/devices/dht.md`
- `doc/c/iot/esp32/devices/stepper-a4988.md`
