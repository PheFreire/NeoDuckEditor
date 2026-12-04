**MOSFET como chave**

> conceito de eletrônica, vale para qualquer placa

O MOSFET de canal N funciona como uma chave controlada por tensão, onde a tensão aplicada no gate em relação ao source abre um caminho de resistência muito baixa entre o drain e o source, acionando cargas de vários amperes com quase nenhuma perda e sem consumir corrente contínua do pino do microcontrolador

> O gate é isolado do resto do MOSFET, como um pequeno capacitor. O pino só gasta corrente no instante de carregar e descarregar esse capacitor, e depois disso o MOSFET fica ligado sem consumir nada do pino

---

**Ligação low-side**

```text
           + fonte da carga (5 V, 12 V, 24 V)
                 │
              [carga]   motor, fita de LED, solenoide
                 │
                 D  drain
pino ──[ 220 ]──┬─ G  gate        MOSFET canal N
                │  S  source
             [ 10k ]  │
                │     │
GND da placa ───┴─────┴── GND da fonte da carga
```

- **gate** (G): recebe o sinal do pino através de um resistor de `100` a `220` ohms, que limita o pico de corrente ao carregar o gate

- **drain** (D): liga na carga

- **source** (S): vai no GND

- **resistor de `10k` entre gate e source**: descarrega o gate e mantém o MOSFET desligado com o pino solto. Sem ele, um gate flutuando pode deixar o MOSFET meio ligado e esquentando

---

> Pino em `1`: o gate fica com `3.3 V`, o MOSFET conduz e a carga liga. Pino em `0`: o gate descarrega, e a carga desliga

> Os GND da fonte da carga e do microcontrolador precisam estar ligados (ver `../basics/power-supply.md`)

---

**MOSFET de nível lógico**

O ponto crítico é a tensão do gate. Muitos MOSFETs populares precisam de `10 V` no gate para ligar por completo, e com `3.3 V` ficam meio ligados, com resistência alta, esquentando e entregando menos tensão à carga:

| MOSFET | Funciona com 3.3 V no gate | Observação |
|--------|----------------------------|------------|
| IRF540N, IRFZ44N, IRF520 | não | resistência especificada só com `10 V` no gate |
| IRLZ44N, IRL540N | razoável | especificado com `4 V` a `5 V`, com `3.3 V` liga mas com mais resistência |
| IRLB8721 | sim | especificado com `4.5 V`, bom resultado em `3.3 V` até alguns amperes |
| AO3400, SI2302 (SMD) | sim | especificado com `2.5 V`, para cargas de até `2 A` a `3 A` |

- Na folha de dados, procure o valor `RDS(on)` especificado com `VGS = 2.5 V` ou `4.5 V`. Esse é o sinal de um MOSFET de nível lógico

- O `VGS(th)` (tensão de limiar) **não** é a tensão que liga o MOSFET. É onde ele **começa** a conduzir uma corrente minúscula. Um MOSFET com limiar de `2 V` ainda pode estar longe de ligado com `3.3 V`

> O módulo vermelho com IRF520 vendido para Arduino não liga direito com `3.3 V`. Com o ESP32, ele mal aciona a carga. Prefira um módulo com IRLZ44N, IRLB8721 ou um com driver de gate

---

**Calculando o calor**

Ligado por completo, o MOSFET se comporta como um resistor muito pequeno, o `RDS(on)`:

```text
calor = RDS(on) * corrente * corrente

IRLB8721 (0.016 ohms com 4.5 V), carga de 3 A

calor = 0.016 * 3 * 3 = 0.14 W    não precisa de dissipador
```

- Com `3.3 V` no gate o `RDS(on)` é maior que o da folha de dados, então reserve uma margem

- O encapsulamento TO-220 sem dissipador aguenta cerca de `1 W`. Acima disso, use dissipador

---

**PWM pelo MOSFET**

O MOSFET é a escolha natural para PWM de motores e fitas de LED:

| Frequência | Resultado |
|------------|-----------|
| `500 Hz` a `2 kHz` | fita de LED sem cintilação, motor com chiado audível |
| `20 kHz` a `25 kHz` | fora da audição, o motor fica silencioso |
| acima de `50 kHz` | o pino não carrega o gate rápido o bastante, o MOSFET esquenta nas transições |

- A cada liga e desliga, o MOSFET passa um instante meio ligado. Quanto maior a frequência, mais vezes isso acontece e mais calor

- Para frequências altas com correntes altas, um chip driver de gate, como o TC4427, carrega o gate com mais corrente do que o pino consegue

---

**MOSFET e transistor**

| Característica | MOSFET de nível lógico | Transistor bipolar e TIP120 |
|----------------|------------------------|-----------------------------|
| controle | tensão no gate | corrente na base |
| perda ligado | `RDS(on)`, poucos miliohms | `0.2 V` a `2 V` fixos |
| corrente do pino | só nas transições | contínua, alguns mA |
| cuidado principal | escolher um de nível lógico | calcular o resistor de base |
| cargas grandes | ótimo | esquenta, precisa de dissipador |

> Cargas indutivas, como motores e solenoides, precisam do diodo flyback também com MOSFET. O diodo interno do MOSFET não protege nesse caso (ver `flyback-diode.md`)
