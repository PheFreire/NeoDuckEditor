**LDR**

> conceito de eletrônica, vale para qualquer placa

O LDR (light dependent resistor) é um resistor cuja resistência diminui quando recebe mais luz, e montado em um divisor de tensão com um resistor fixo ele transforma a quantidade de luz em uma tensão que a entrada analógica lê, servindo para detectar dia e noite, sombras e mudanças de iluminação

---

**Valores típicos**

| Iluminação | Resistência do LDR GL5528 |
|------------|---------------------------|
| sol direto | menos de `1k` |
| sala iluminada | `5k` a `20k` |
| penumbra | `50k` a `100k` |
| escuro total | mais de `1M` |

- A resposta não é linear. Dobrar a luz não divide a resistência pela metade

- O LDR varia muito de uma peça para outra. Use para comparar "mais claro" e "mais escuro", e não para medir a luz em lux

- Ele é lento: leva dezenas de milissegundos para responder ao clarear e até segundos ao escurecer

---

**Ligação**

```text
3.3 V ──[ LDR ]──┬──[ 10k ]── GND
                 │
             pino do ADC

mais luz   →  tensão sobe
menos luz  →  tensão desce
```

- O resistor fixo de `10k` dá a maior variação na faixa de luz de uma sala. Para ambientes escuros, um resistor maior, como `47k` ou `100k`, aumenta a sensibilidade

- Com o LDR do lado do GND e o resistor do lado do `3.3 V`, a lógica se inverte e mais luz baixa a tensão (ver `../basics/voltage-divider.md`)

---

**Calculando a resistência**

Com a tensão lida no meio do divisor, a resistência do LDR sai da conta do divisor:

```text
LDR em cima, resistor fixo embaixo

R do LDR = R fixo * (3.3 - Vout) / Vout
```

```text
Vout = 1.1 V, resistor fixo de 10k

R do LDR = 10000 * (3.3 - 1.1) / 1.1 = 20 000 ohms
```

---

**Módulo LDR**

O módulo com LDR, trimpot e comparador LM393 tem duas saídas:

| Pino | Saída |
|------|-------|
| `AO` | a tensão do divisor, para o ADC |
| `DO` | digital, muda de nível quando a luz passa do limite ajustado no trimpot |

- A saída `DO` dispensa o ADC: o pino lê só claro ou escuro

- Alimentado em `3.3 V`, as duas saídas ficam dentro do limite do pino

---

**Histerese**

Uma luz que oscila perto do limite faz o código alternar entre claro e escuro muitas vezes por segundo. Dois limites diferentes resolvem:

- Acende a lâmpada quando a leitura cai abaixo de um valor baixo

- Apaga só quando a leitura sobe acima de um valor mais alto

- Entre os dois, mantém o estado atual

> Se o LDR fica perto da lâmpada que ele controla, a luz da lâmpada acesa faz o LDR "ver dia" e apagá-la, em um ciclo sem fim. Aponte o LDR para longe da lâmpada
