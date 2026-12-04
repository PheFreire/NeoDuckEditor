**Hardware e eletrônica**

> conceito de eletrônica, vale para qualquer placa

Este diretório reúne a eletrônica necessária para ligar componentes em um microcontrolador sem queimar nada, explicando como calcular resistores, como dividir e converter tensões, como acionar cargas que puxam mais corrente do que um pino aguenta, como alimentar motores e como funcionam por dentro os sensores e módulos mais comuns, sem depender de uma placa ou de um framework específico

> O código que conversa com cada componente fica junto da placa que o usa. Para o ESP32, a parte de software de cada componente está em `doc/c/iot/esp32/devices/`, e as notas daqui explicam o que acontece do lado de fora do chip

---

**Grandezas básicas**

| Grandeza | Símbolo | Unidade | O que é |
|----------|---------|---------|---------|
| tensão | `V` | volt (`V`) | a diferença de potencial entre dois pontos, o "empurrão" da corrente |
| corrente | `I` | ampere (`A`) | quanta carga passa por um ponto a cada segundo |
| resistência | `R` | ohm | quanto um componente se opõe à passagem da corrente |
| potência | `P` | watt (`W`) | quanta energia é consumida ou vira calor a cada segundo |
| capacitância | `C` | farad (`F`) | quanta carga um capacitor guarda para cada volt |

| Prefixo | Valor | Exemplo |
|---------|-------|---------|
| `M` | 1 000 000 | `1M` é 1 000 000 ohms |
| `k` | 1 000 | `10k` é 10 000 ohms |
| `m` | 0.001 | `20 mA` é 0.020 A |
| `u` | 0.000 001 | `100 uF` |
| `n` | 0.000 000 001 | `100 nF` |
| `p` | 0.000 000 000 001 | `22 pF` |

- Em esquemas e nas lojas, o valor de um resistor costuma vir sem a unidade, como `220`, `4k7` (4 700 ohms) ou `10k`. A letra no lugar da vírgula evita que um ponto apagado na impressão mude o valor

- Toda tensão é medida em relação a um ponto de referência, o **GND** (terra, `0 V`). Dizer que um pino está em `3.3 V` significa `3.3 V` acima do GND do circuito

---

**Regras que evitam queimar componentes**

- **GND comum**: todas as fontes e módulos que trocam sinais precisam ter o GND ligado entre si. Sem isso, os níveis lógicos não têm referência e o circuito se comporta de forma aleatória (ver `basics/power-supply.md`)

- **Nível lógico**: um pino de `3.3 V` não aceita `5 V` na entrada. Sinais de módulos de `5 V` passam por um divisor ou por um conversor de nível (ver `basics/level-shifting.md`)

- **Corrente por pino**: um GPIO fornece só alguns miliamperes. Motores, relés, fitas de LED e solenoides são acionados por um transistor ou MOSFET (ver `switching/transistor.md`)

- **Cargas indutivas**: bobinas de motor, relé e solenoide geram um pico de tensão ao desligar. Um diodo em paralelo protege o transistor (ver `switching/flyback-diode.md`)

- **Motores com fonte própria**: servos, motores DC e motores de passo nunca são alimentados pelo pino de `3.3 V` ou `5 V` da placa de desenvolvimento

- **Resistor no LED**: um LED ligado direto em um pino ou em uma fonte queima, ou danifica o pino (ver `basics/led.md`)

- **Montar desligado**: ligue e desligue fios com o circuito sem energia, e confira a polaridade antes de ligar

---

**Diretórios**

| Diretório | O que cobre |
|-----------|-------------|
| `basics/` | lei de Ohm, resistores, LED, divisor de tensão, capacitores, alimentação e conversão de nível |
| `switching/` | transistor, TIP120, MOSFET, diodo flyback e relé, para acionar cargas |
| `actuators/` | ponte H para motor DC, servo, motor de passo e driver A4988 |
| `sensors/` | botão, potenciômetro, LDR, PIR, IR de obstáculo, receptor IR, ultrassônico e DHT |
| `modules/` | display LCD, RTC, Bluetooth HC-05, cartão SD e módulos de Wi-Fi |

---

**Docs deste diretório**

- `basics/ohms-law.md`: a relação entre tensão, corrente e resistência, e a potência dissipada

- `basics/resistors.md`: código de cores, valores comerciais, série e paralelo, pull-up e pull-down

- `basics/led.md`: polaridade, tensão de cada cor e cálculo do resistor

- `basics/voltage-divider.md`: dois resistores que transformam uma tensão em outra menor

- `basics/capacitors.md`: tipos, leitura do valor, desacoplamento e capacitor de reserva para motores

- `basics/power-supply.md`: fonte chaveada, step-down, orçamento de corrente e GND comum

- `basics/level-shifting.md`: conversa entre módulos de `5 V` e pinos de `3.3 V`

- `switching/transistor.md`: transistor NPN e TIP120 como chave, resistor de base

- `switching/mosfet.md`: MOSFET de canal N como chave, MOSFET de nível lógico, resistor de gate

- `switching/flyback-diode.md`: proteção contra o pico de tensão das bobinas

- `switching/relay.md`: bobina, contatos, módulo relé com optoacoplador e cuidados com a rede elétrica

- `actuators/h-bridge.md`: girar um motor DC para os dois lados e controlar a velocidade

- `actuators/servo.md`: pulso de controle, servo comum e MG996R, alimentação

- `actuators/stepper-motor.md`: motor de passo NEMA 17, bobinas, passos e torque

- `actuators/a4988.md`: o driver do motor de passo, microstepping e ajuste de corrente

- `sensors/buttons.md`: ligação de botões, bounce e filtro RC

- `sensors/potentiometer.md`: divisor de tensão ajustável para entradas analógicas

- `sensors/ldr.md`: resistor que muda com a luz

- `sensors/pir.md`: sensor de movimento por infravermelho passivo

- `sensors/ir-obstacle.md`: sensor de obstáculo com emissor e receptor IR

- `sensors/ir-receiver.md`: receptor de controle remoto e o protocolo NEC

- `sensors/ultrasonic.md`: medição de distância pelo eco do som

- `sensors/dht.md`: temperatura e umidade com o DHT11 e o DHT22

- `modules/lcd-hd44780.md`: display LCD de caracteres e o adaptador I2C

- `modules/rtc-ds3231.md`: relógio de tempo real com bateria e registradores em BCD

- `modules/hc05.md`: Bluetooth clássico pela UART

- `modules/sd-card.md`: cartão SD pelo barramento SPI

- `modules/wifi-modules.md`: módulos de Wi-Fi externos, antena e amplificador

---

**Ferramentas**

| Ferramenta | Para que serve |
|------------|----------------|
| protoboard | montar o circuito sem solda. As trilhas laterais são a alimentação e cada coluna de 5 furos é um nó |
| jumpers | fios com ponta macho ou fêmea para ligar placa, protoboard e módulos |
| multímetro | medir tensão, corrente, resistência e continuidade. É a primeira ferramenta para achar um defeito |
| fonte de bancada | fonte com tensão e limite de corrente ajustáveis, evita queimar tudo em um curto |
| ferro de solda | prender os pinos dos módulos e fazer ligações definitivas |

- Antes de ligar um módulo novo, meça com o multímetro a tensão que chega nele

- Na escala de continuidade o multímetro apita quando dois pontos estão ligados. Serve para achar fio partido, mau contato na protoboard e o par de fios de cada bobina de um motor de passo

> As trilhas da protoboard aguentam pouco mais de `1 A` e têm mau contato com o tempo. Motores e fontes de vários amperes são ligados por bornes ou fios soldados, e não pela protoboard

---

**Veja na ordem**

- `doc/c/iot/hardware/basics/ohms-law.md`
- `doc/c/iot/hardware/basics/resistors.md`
- `doc/c/iot/hardware/basics/led.md`
- `doc/c/iot/hardware/basics/voltage-divider.md`
- `doc/c/iot/hardware/basics/level-shifting.md`
- `doc/c/iot/hardware/basics/capacitors.md`
- `doc/c/iot/hardware/basics/power-supply.md`
- `doc/c/iot/hardware/switching/transistor.md`
- `doc/c/iot/hardware/switching/mosfet.md`
- `doc/c/iot/hardware/switching/flyback-diode.md`
- `doc/c/iot/hardware/switching/relay.md`
- `doc/c/iot/hardware/actuators/h-bridge.md`
- `doc/c/iot/hardware/actuators/servo.md`
- `doc/c/iot/hardware/actuators/stepper-motor.md`
- `doc/c/iot/hardware/actuators/a4988.md`
- `doc/c/iot/hardware/sensors/buttons.md`
- `doc/c/iot/hardware/sensors/potentiometer.md`
- `doc/c/iot/hardware/sensors/ldr.md`
- `doc/c/iot/hardware/sensors/pir.md`
- `doc/c/iot/hardware/sensors/ir-obstacle.md`
- `doc/c/iot/hardware/sensors/ir-receiver.md`
- `doc/c/iot/hardware/sensors/ultrasonic.md`
- `doc/c/iot/hardware/sensors/dht.md`
- `doc/c/iot/hardware/modules/lcd-hd44780.md`
- `doc/c/iot/hardware/modules/rtc-ds3231.md`
- `doc/c/iot/hardware/modules/hc05.md`
- `doc/c/iot/hardware/modules/sd-card.md`
- `doc/c/iot/hardware/modules/wifi-modules.md`
