**LED**

> conceito de eletrônica, vale para qualquer placa

O LED é um diodo que emite luz quando a corrente passa por ele no sentido certo, e diferente de uma lâmpada ele não limita a própria corrente, então sempre precisa de um resistor em série que define quanta corrente passa e, com isso, o brilho e a vida útil

```text
pino ──[ 220 ]──►|── GND
                 LED
```

- **anodo** (`+`): a perna mais longa. Vai para o lado positivo, o pino ou a fonte

- **catodo** (`-`): a perna mais curta, do lado chanfrado do corpo. Vai para o GND

---

> Ligado ao contrário o LED simplesmente não acende, sem queimar, desde que a tensão seja baixa como `3.3 V` ou `5 V`

> Sem resistor, o LED puxa toda a corrente que a fonte ou o pino conseguir entregar. O LED queima ou o pino do microcontrolador é danificado

---

**Tensão de cada cor**

Um LED aceso "consome" uma tensão quase fixa, chamada tensão direta (`Vf`), que depende da cor:

| Cor | Tensão direta típica |
|-----|----------------------|
| infravermelho | `1.2 V` a `1.5 V` |
| vermelho | `1.8 V` a `2.1 V` |
| amarelo, laranja | `2.0 V` a `2.2 V` |
| verde | `2.0 V` a `3.2 V`, depende do tipo |
| azul, branco | `2.8 V` a `3.4 V` |

- O valor exato está na folha de dados do LED. Sem ela, use a tabela

- Azul e branco ficam no limite com `3.3 V`: acendem fracos ou nem acendem ligados a um pino de `3.3 V`

---

**Calculando o resistor**

A tensão que sobra sobre o resistor é a da fonte menos a do LED. A lei de Ohm dá o resistor para a corrente desejada (ver `ohms-law.md`):

```text
R = (V da fonte - Vf do LED) / corrente
```

```text
LED vermelho em um pino de 3.3 V, com 10 mA

R = (3.3 - 2.0) / 0.010 = 130 ohms    →  usa 150 ou 220
```

```text
LED branco em 5 V, com 15 mA

R = (5.0 - 3.2) / 0.015 = 120 ohms    →  usa 150
```

| Corrente | Brilho |
|----------|--------|
| `1 mA` a `5 mA` | suficiente para um indicador em ambiente fechado |
| `10 mA` | brilho bom, uso comum |
| `20 mA` | o máximo da maioria dos LEDs de 5 mm |

> Na prática, `220` ou `330` em `3.3 V` funcionam para quase todo LED indicador. Nunca use menos que a conta indica

---

**Limite do pino**

Um GPIO fornece só alguns miliamperes. No ESP32 o recomendado é até cerca de `20 mA` por pino, e a soma de todos os pinos também tem limite:

- Um ou dois LEDs indicadores ligados direto nos pinos estão dentro do limite

- Muitos LEDs, LEDs de alta potência e fitas de LED precisam de um transistor ou MOSFET entre o pino e a carga (ver `../switching/mosfet.md`)

---

**Brilho com PWM**

Para variar o brilho, a corrente não é diminuída aos poucos. O pino liga e desliga muito rápido, mais de 100 vezes por segundo, e o olho vê a média:

```text
duty de 25%   ▔▁▁▁▔▁▁▁▔▁▁▁    aparece fraco
duty de 75%   ▔▔▔▁▔▔▔▁▔▔▔▁    aparece forte
```

- O resistor é calculado para o LED totalmente aceso. O PWM só muda o tempo que ele fica ligado

- O olho não percebe o brilho de forma linear. A diferença entre `10%` e `20%` parece maior que entre `80%` e `90%`

> No ESP32 o PWM é gerado pelo periférico LEDC (ver `doc/c/iot/esp32/ledc/ledc.md`)

---

**LED RGB**

Um LED RGB tem três LEDs no mesmo corpo, vermelho, verde e azul, com quatro pernas:

- **catodo comum**: a perna mais longa vai no GND, e cada cor acende com `1` no seu pino

- **anodo comum**: a perna mais longa vai no positivo, e cada cor acende com `0` no seu pino

- Cada cor precisa do seu próprio resistor, calculado com a tensão daquela cor

> Uma perna em comum com um único resistor faz as cores dividirem a corrente de forma desigual, e só a cor de menor tensão acende direito
