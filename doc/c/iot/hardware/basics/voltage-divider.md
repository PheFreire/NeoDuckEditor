**Divisor de tensão**

> conceito de eletrônica, vale para qualquer placa

O divisor de tensão é formado por dois resistores em série entre uma tensão e o GND, e o ponto do meio entre eles fica com uma fração fixa da tensão de entrada, o que serve para baixar um sinal de `5 V` para `3.3 V`, medir uma bateria maior que o ADC aceita e ler sensores resistivos como o LDR e o potenciômetro

```text
Vin ──[ R1 ]──┬──[ R2 ]── GND
              │
             Vout

Vout = Vin * R2 / (R1 + R2)
```

- `Vin`: a tensão que entra no divisor

- `R1`: o resistor de cima, entre a entrada e a saída

- `R2`: o resistor de baixo, entre a saída e o GND

- `Vout`: a tensão no ponto do meio, sempre menor que `Vin`

---

> A saída é proporcional: dobrando `Vin`, `Vout` também dobra. Por isso o divisor funciona para sinais que variam, como uma bateria descarregando, e não só para tensões fixas

> O divisor só serve para **sinais**, que puxam corrente quase nula. Ele não alimenta nada: ligando uma carga na saída, a corrente dela muda a conta e a tensão cai

---

**5 V para 3.3 V**

O caso mais comum é baixar a saída de um módulo de `5 V` para entrar em um pino de `3.3 V`:

```text
saída do módulo (5 V) ──[ 1k ]──┬──[ 2k ]── GND
                                │
                           pino do ESP32

Vout = 5 * 2000 / (1000 + 2000) = 3.33 V
```

| R1 | R2 | Vout com 5 V |
|----|----|--------------|
| `1k` | `2k` | `3.33 V` |
| `1k` | `2k2` | `3.44 V` |
| `2k2` | `3k3` | `3.0 V` |
| `10k` | `20k` | `3.33 V` |
| `4k7` | `10k` | `3.40 V` |

- Sem um resistor de `2k`, dois de `1k` em série fazem o papel dele

- `3.0 V` ainda é lido como nível alto e dá uma margem de segurança

> O divisor funciona só em um sentido, do módulo de `5 V` para o pino. Para barramentos onde os dois lados falam pelo mesmo fio, como o I2C, use um conversor de nível (ver `level-shifting.md`)

---

**Escolhendo o tamanho dos resistores**

A proporção entre `R1` e `R2` define a tensão, mas o tamanho absoluto também importa:

- **baixos demais** (centenas de ohms): o divisor puxa muita corrente da fonte o tempo todo e esquenta. Com `100` e `200` em `5 V`, são `17 mA` desperdiçados

- **altos demais** (megaohms): o pino de entrada e o ruído passam a influenciar a tensão, e sinais rápidos ficam arredondados

- **faixa comum**: de `1k` a `100k`. Para sinais rápidos, como o ECHO do ultrassônico, use `1k` e `2k`. Para medir bateria, use valores altos como `100k` e `100k`, que gastam pouca bateria

---

**Medindo uma tensão maior que o ADC aceita**

O ADC do ESP32 lê até cerca de `3.1 V`. Para medir uma bateria de `7.4 V`, o divisor reduz a tensão e o código multiplica de volta:

```text
bateria (até 8.4 V) ──[ 100k ]──┬──[ 33k ]── GND
                                │
                            pino do ADC

Vout máximo = 8.4 * 33000 / 133000 = 2.08 V
tensão da bateria = Vout * (100k + 33k) / 33k = Vout * 4.03
```

> Escolha os resistores para que a tensão máxima de entrada ainda fique abaixo do limite do ADC, com folga. A conta de volta usa os valores reais dos resistores, que podem ser medidos com o multímetro para mais precisão

---

**Sensores resistivos**

Quando um dos resistores é um sensor que muda de valor, a saída do divisor passa a variar com o que o sensor mede:

```text
3.3 V ──[ LDR ]──┬──[ 10k ]── GND
                 │
             pino do ADC

mais luz  →  LDR com resistência menor  →  Vout sobe
menos luz →  LDR com resistência maior  →  Vout desce
```

- O resistor fixo é escolhido perto do valor que o sensor tem no meio da faixa que interessa, o que dá a maior variação de tensão nessa faixa

- Trocar o sensor e o resistor fixo de lugar inverte o sentido da leitura

> O potenciômetro é um divisor de tensão inteiro em um componente, com o ponto do meio ajustado pelo eixo (ver `../sensors/potentiometer.md`)
