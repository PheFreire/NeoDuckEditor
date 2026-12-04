**Ponte H**

> conceito de eletrônica, vale para qualquer placa

A ponte H é um circuito com quatro chaves dispostas em forma de H em volta de um motor DC, que permite inverter a polaridade aplicada no motor para girá-lo nos dois sentidos, frear e, com PWM em uma das entradas, controlar a velocidade, tudo a partir de dois ou três sinais lógicos do microcontrolador

> Um motor DC gira para um lado com `+` em um terminal e `-` no outro, e para o outro lado com a polaridade invertida. A ponte H faz essa inversão eletronicamente, sem trocar fios

---

```text
      + fonte do motor
       │           │
     [S1]        [S3]
       │           │
       ├── motor ──┤
       │           │
     [S2]        [S4]
       │           │
      GND         GND

S1 e S4 ligadas  →  corrente da esquerda para a direita  →  gira para um lado
S3 e S2 ligadas  →  corrente da direita para a esquerda  →  gira para o outro
```

> Ligar S1 e S2 ao mesmo tempo, as duas do mesmo lado, cria um curto direto entre a fonte e o GND e queima a ponte. Os chips de ponte H impedem isso por dentro, e o código só controla as entradas lógicas

---

**Entradas de controle**

Os módulos de ponte H recebem, por motor, duas entradas de direção e uma de habilitação:

| IN1 | IN2 | EN | Motor |
|-----|-----|----|-------|
| `1` | `0` | `1` | gira para um lado |
| `0` | `1` | `1` | gira para o outro lado |
| `0` | `0` | `1` | solto, para por inércia |
| `1` | `1` | `1` | freio, os dois terminais ligados juntos, para rápido |
| qualquer | qualquer | `0` | desligado, solto |

- Com PWM no `EN`, a velocidade muda e a direção continua definida por `IN1` e `IN2`

- Nos módulos sem pino `EN`, como o L9110S e o DRV8833, o PWM vai direto em uma das entradas de direção, com a outra fixa em `0`

- O sentido real de cada combinação depende de como o motor foi ligado. Se girar ao contrário, troque os dois fios do motor ou inverta no código

---

**Módulos comuns**

| Módulo | Tensão do motor | Corrente por motor | Queda de tensão | Observação |
|--------|-----------------|--------------------|-----------------|------------|
| L298N | `5 V` a `35 V` | `2 A` | `2 V` a `3 V` | grande, esquenta, perde muita tensão, popular |
| L9110S | `2.5 V` a `12 V` | `0.8 A` | pequena | barato, para motores pequenos, sem pino EN |
| TB6612FNG | `4.5 V` a `13.5 V` | `1.2 A`, pico de `3.2 A` | pequena | MOSFETs, rendimento alto, lógica de `3.3 V` |
| DRV8833 | `2.7 V` a `10.8 V` | `1.2 A`, pico de `2 A` | pequena | MOSFETs, pequeno, sem pino EN |
| BTS7960 | `6 V` a `27 V` | até `43 A` | pequena | para motores grandes, uma ponte por módulo |

- Todos aceitam `3.3 V` nas entradas lógicas

- O L298N usa transistores bipolares e perde de `2 V` a `3 V`. Um motor de `6 V` em uma fonte de `6 V` recebe só `3 V` a `4 V` e fica fraco. Para motores pequenos, o TB6612FNG ou o DRV8833 rendem muito mais

---

**L298N**

```text
          ┌───────────────────────────┐
OUT1 ─────┤ motor A           motor B ├───── OUT3
OUT2 ─────┤                           ├───── OUT4
          │                           │
12V ──────┤ alimentação do motor      │
GND ──────┤ GND comum                 │
5V ───────┤ saída ou entrada de 5 V   │
          │                           │
ENA ──────┤ jumper ou PWM do motor A  │
IN1 IN2 ──┤ direção do motor A        │
IN3 IN4 ──┤ direção do motor B        │
ENB ──────┤ jumper ou PWM do motor B  │
          └───────────────────────────┘
```

- **ENA e ENB**: vêm com um jumper que deixa o motor sempre habilitado em velocidade máxima. Para controlar a velocidade, **remova o jumper** e ligue o pino de cima ao PWM

- **jumper do regulador de 5 V**: com ele, o módulo gera `5 V` a partir do `12V` e o pino `5V` vira uma saída. Ele só pode ficar quando a alimentação do motor é de no máximo `12 V`

- **GND**: o GND da fonte do motor e o GND do microcontrolador ficam juntos nesse borne

> O pino `5V` do L298N com o regulador ativo entrega pouca corrente. Ele pode alimentar a lógica do próprio módulo, mas não serve para alimentar o ESP32 com Wi-Fi de forma confiável

---

**Corrente do motor**

Um motor DC puxa a maior corrente ao arrancar e quando é travado, chamada corrente de stall, que pode ser 5 a 10 vezes a corrente girando livre:

- Escolha a ponte H pela corrente de stall do motor, e não pela corrente girando

- A fonte do motor precisa aguentar o pico de partida, com um eletrolítico de `100 uF` a `470 uF` perto da ponte (ver `../basics/capacitors.md`)

- Um cerâmico de `100 nF` nos terminais do motor reduz o ruído que atrapalha sensores e o Wi-Fi

---

**Rampa de velocidade**

Mudar de velocidade máxima em um sentido para máxima no outro de uma vez cria o maior pico de corrente possível, porque o motor ainda girando age como gerador:

- Aumente e diminua o duty do PWM aos poucos, em degraus ao longo de algumas centenas de milissegundos

- Antes de inverter, reduza a velocidade até zero e espere o motor parar

> No ESP32, as entradas de direção são GPIOs e a velocidade é um canal do LEDC (ver `doc/c/iot/esp32/devices/h-bridge.md`)
