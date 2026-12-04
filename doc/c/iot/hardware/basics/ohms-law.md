**Lei de Ohm**

> conceito de eletrônica, vale para qualquer placa

A lei de Ohm diz que a corrente que passa por um resistor é proporcional à tensão aplicada nele e inversamente proporcional à sua resistência, e é a conta usada para escolher quase todo resistor de um circuito, como o do LED, o da base de um transistor e os de um divisor de tensão

```text
V = R * I        tensão = resistência * corrente

I = V / R        corrente = tensão / resistência

R = V / I        resistência = tensão / corrente
```

- `V`: a tensão em volts **sobre** o componente, ou seja, a diferença entre os dois terminais dele

- `I`: a corrente em amperes que passa por ele

- `R`: a resistência em ohms

---

> Use as unidades base nas contas: volts, amperes e ohms. Um erro comum é dividir por `20` em vez de `0.020` ao usar `20 mA`, chegando em um resistor 1000 vezes menor

> A tensão que entra na conta é a que fica **sobre** o resistor, e não a da fonte. Em um LED ligado em `3.3 V`, parte da tensão fica no LED e só o resto fica no resistor

---

```text
fonte de 5 V com um resistor de 1k

I = V / R = 5 / 1000 = 0.005 A = 5 mA
```

---

**Potência**

Todo resistor transforma em calor a energia da corrente que passa por ele. A potência diz quanto calor, e o resistor precisa aguentar esse valor:

```text
P = V * I        potência = tensão sobre o componente * corrente

P = R * I * I    a mesma conta usando a resistência

P = V * V / R    a mesma conta sem a corrente
```

| Resistor comum | Potência máxima |
|----------------|-----------------|
| pequeno, de protoboard | `0.25 W` (1/4 W) |
| médio | `0.5 W` |
| de fio, corpo de cerâmica | `5 W` ou mais |

```text
resistor de 100 ohms com 12 V sobre ele

I = 12 / 100 = 0.12 A
P = 12 * 0.12 = 1.44 W    um resistor de 1/4 W queima, precisa de 2 W ou mais
```

> Escolha um resistor que aguente pelo menos o dobro da potência calculada. Trabalhando no limite ele esquenta demais e muda de valor com o tempo

---

**Série e paralelo**

Componentes em **série** ficam um depois do outro e são atravessados pela mesma corrente. As tensões sobre cada um somam a tensão total:

```text
+5 V ──[ R1 ]──[ R2 ]── GND

R total = R1 + R2
```

Componentes em **paralelo** ficam lado a lado, ligados aos mesmos dois pontos, e têm a mesma tensão. As correntes de cada um somam a corrente total:

```text
       ┌──[ R1 ]──┐
+5 V ──┤          ├── GND
       └──[ R2 ]──┘

R total = (R1 * R2) / (R1 + R2)
```

- Dois resistores iguais em paralelo dão metade do valor. Dois de `10k` em paralelo dão `5k`

- É assim que se chega em um valor que não existe pronto, juntando resistores comerciais

---

**Corrente que cada parte consome**

A mesma conta vale para saber quanta corrente o circuito inteiro puxa da fonte, somando as cargas em paralelo:

| Carga | Corrente típica |
|-------|-----------------|
| ESP32 com Wi-Fi transmitindo | até `250 mA` em picos |
| LED indicador | `5 mA` a `20 mA` |
| bobina de relé de `5 V` | `70 mA` a `90 mA` |
| servo pequeno se movendo | `100 mA` a `700 mA` |
| servo MG996R travado | até `2.5 A` |
| motor de passo NEMA 17 | `1 A` a `2 A` por bobina |

> A fonte precisa entregar a soma de todas as cargas ao mesmo tempo, com folga. O cálculo completo de alimentação está em `power-supply.md`
