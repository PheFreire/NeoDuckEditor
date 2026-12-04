**Transistor como chave**

> conceito de eletrônica, vale para qualquer placa

O transistor bipolar NPN funciona como uma chave controlada por corrente, onde uma corrente pequena saindo do pino do microcontrolador para a base libera uma corrente muito maior entre o coletor e o emissor, permitindo acionar relés, motores pequenos, buzzers e fitas de LED que puxam mais do que um GPIO aguenta

> O pino do microcontrolador nunca alimenta a carga. Ele só controla o transistor, e a energia da carga vem direto da fonte, passando pelo transistor até o GND

---

**Ligação low-side**

A forma mais comum coloca o transistor entre a carga e o GND, por isso o nome low-side, o lado de baixo:

```text
          + fonte da carga (5 V, 12 V)
                │
             [carga]   relé, motor, LED
                │
                C  coletor
pino ──[ 1k ]──┬─ B  base        NPN
               │  E  emissor
            [ 10k ]  │
               │     │
GND da placa ──┴─────┴── GND da fonte da carga
```

- **base** (B): recebe o sinal do pino através do resistor de base

- **coletor** (C): liga na carga, que está ligada no positivo da fonte

- **emissor** (E): vai direto no GND, o mesmo GND do microcontrolador

- **resistor de `10k` entre base e GND**: mantém o transistor desligado enquanto o pino está solto, como durante o boot do microcontrolador

---

> Pino em `1`: corre corrente pela base, o transistor conduz e a carga liga. Pino em `0`: sem corrente na base, a carga desliga

> A fonte da carga pode ter uma tensão diferente da do microcontrolador, como `12 V`, desde que os GND estejam ligados entre si (ver `../basics/power-supply.md`)

---

**Calculando o resistor de base**

O transistor multiplica a corrente da base por um ganho chamado `hFE`. Para funcionar como chave ele precisa estar **saturado**, totalmente ligado, o que pede uma corrente de base bem maior que o mínimo:

```text
corrente de base mínima = corrente da carga / hFE
corrente de base usada  = mínima * 3 a 5        para garantir a saturação
R da base = (tensão do pino - 0.7) / corrente de base usada
```

```text
relé de 5 V com bobina de 70 mA, transistor 2N2222 (hFE perto de 100), pino de 3.3 V

base mínima = 0.070 / 100 = 0.7 mA
base usada  = 0.7 mA * 4 = 2.8 mA
R = (3.3 - 0.7) / 0.0028 = 928 ohms    →  usa 1k
```

- O `0.7 V` é a queda entre base e emissor, que o transistor consome sempre que está conduzindo

- Corrente de base baixa demais deixa o transistor meio ligado: a carga recebe menos tensão e o transistor esquenta

---

**Transistores comuns**

| Transistor | Corrente máxima | hFE típico | Uso |
|------------|-----------------|------------|-----|
| BC547, BC337 | `100 mA`, `800 mA` | 100 a 400 | relé, buzzer, LEDs |
| 2N2222, S8050 | `600 mA` a `800 mA` | 100 a 300 | relé, motor pequeno, fita de LED curta |
| TIP120, TIP122 | `5 A` | perto de 1000 | motor DC, solenoide, fita de LED |

> A ordem das pernas muda de um modelo para outro. O BC547 e o 2N2222 de plástico não têm a mesma ordem. Confira na folha de dados do modelo exato

---

**TIP120**

O TIP120 é um Darlington, dois transistores em cascata dentro do mesmo corpo. O ganho fica perto de `1000`, então uma corrente de base de poucos miliamperes controla vários amperes:

```text
motor de 1 A, pino de 3.3 V

base mínima = 1 / 1000 = 1 mA
base usada  = 1 mA * 3 = 3 mA
R = (3.3 - 1.4) / 0.003 = 633 ohms    →  usa 560 ou 680
```

- A queda entre base e emissor é de cerca de `1.4 V`, por serem dois transistores

- Pernas, com a parte escrita virada para você: base, coletor, emissor. A aba de metal é o coletor

- O TIP120 tem um diodo de proteção interno entre coletor e emissor, mas para motores e relés um diodo flyback na carga ainda é o recomendado (ver `flyback-diode.md`)

---

**O problema do TIP120**

Mesmo totalmente ligado, o Darlington mantém cerca de `1 V` a `2 V` entre coletor e emissor. Essa tensão é perdida e vira calor:

```text
motor de 2 A pelo TIP120

calor = 2 V * 2 A = 4 W    precisa de dissipador de calor

o mesmo motor por um MOSFET IRLZ44N (0.025 ohms)

calor = 0.025 * 2 * 2 = 0.1 W    não precisa de dissipador
```

- A carga também recebe `2 V` a menos. Uma fita de `12 V` acende como se tivesse `10 V`

- Para correntes acima de `1 A`, um MOSFET de nível lógico desperdiça muito menos (ver `mosfet.md`)

> O TIP120 é fácil de usar e tolera erros, por isso aparece em kits e tutoriais. Para cargas pequenas e médias ele resolve. Para cargas de vários amperes, prefira o MOSFET

---

**PWM pelo transistor**

O transistor também liga e desliga rápido o bastante para controlar a velocidade de um motor ou o brilho de uma fita de LED com PWM:

- Frequências de `1 kHz` a `20 kHz` funcionam bem com o TIP120

- Acima de `20 kHz` o motor para de chiar, mas o transistor perde mais tempo ligando e desligando e esquenta mais

> No ESP32 o PWM vem do periférico LEDC, ligado ao mesmo resistor de base (ver `doc/c/iot/esp32/devices/mosfet-load.md`)
