**Diodo flyback**

> conceito de eletrônica, vale para qualquer placa

O diodo flyback é um diodo ligado em paralelo com uma carga indutiva, como a bobina de um relé, um motor DC ou um solenoide, ao contrário da polaridade da fonte, para dar um caminho à corrente que a bobina tenta manter quando é desligada, evitando o pico de tensão que queima o transistor ou o MOSFET que a acionava

> Uma bobina resiste a mudanças de corrente. Quando o transistor desliga de repente, a bobina tenta manter a corrente passando e, sem caminho, gera uma tensão de dezenas ou centenas de volts nos terminais, por uma fração de segundo. É esse pico que destrói o transistor

---

**Ligação**

```text
+ fonte da carga ──┬───────────┐
                   │           │
                [bobina]     ──┴──  catodo, lado da faixa
                   │          / \   diodo
                   │          ───   anodo
                   │           │
                   ├───────────┘
                   │
         coletor ou drain do transistor
```

- O **catodo**, o lado com a faixa no corpo do diodo, vai no positivo da fonte

- O **anodo** vai no lado da carga que liga no transistor

- Com a carga ligada, o diodo fica em polarização reversa e não conduz nada

- Ao desligar, a corrente da bobina passa pelo diodo e volta para a própria bobina, se dissipando sem pico

---

> Ligado ao contrário, o diodo cria um curto entre a fonte e o transistor quando a carga liga. O transistor ou o diodo queimam na hora

> O diodo vai o mais perto possível da bobina, soldado nos terminais dela quando possível

---

**Qual diodo usar**

| Diodo | Tipo | Uso |
|-------|------|-----|
| 1N4007 | retificador comum | relés e solenoides ligados e desligados de vez em quando |
| 1N4148 | sinal rápido | relés pequenos, correntes até `200 mA` |
| 1N5819, SS34 | Schottky | motores com PWM, corrente alta e chaveamento rápido |
| UF4007 | retificador rápido | motores com PWM e tensões acima de `40 V` |

- O diodo precisa aguentar a mesma corrente que a carga puxa

- Com PWM, o diodo conduz a cada ciclo. Um 1N4007 é lento demais para frequências altas e esquenta, por isso Schottky

---

**Quando o diodo já existe**

| Circuito | Precisa colocar o diodo |
|----------|-------------------------|
| módulo relé pronto | não, ele já tem o diodo na placa |
| ponte H em módulo (L298N, TB6612FNG, DRV8833) | não, os diodos são internos ou estão na placa |
| driver de motor de passo (A4988) | não |
| relé solto acionado por transistor | **sim** |
| motor DC acionado por MOSFET ou TIP120 | **sim** |
| solenoide, eletroímã, válvula | **sim** |

> Cargas não indutivas, como LEDs, fitas de LED e resistores de aquecimento, não geram o pico e não precisam do diodo

---

**Motor com rotação nos dois sentidos**

Um diodo em paralelo só funciona em cargas que sempre recebem a tensão no mesmo sentido. Um motor que gira para os dois lados troca a polaridade, e um único diodo viraria um curto em um dos sentidos:

- O controle dos dois sentidos é feito por uma ponte H, que já inclui a proteção (ver `../actuators/h-bridge.md`)

- Nunca coloque um diodo em paralelo com um motor ligado a uma ponte H
