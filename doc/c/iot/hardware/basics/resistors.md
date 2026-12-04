**Resistores**

> conceito de eletrônica, vale para qualquer placa

O resistor é o componente que limita a corrente e divide a tensão em um circuito, usado para proteger LEDs, controlar a base de transistores, definir o nível de um pino que estaria solto com pull-up e pull-down, e montar divisores de tensão para ler sinais maiores que o pino aceita

> O resistor não tem polaridade. Ele funciona igual nos dois sentidos e pode ser ligado de qualquer lado

---

**Código de cores**

Resistores pequenos mostram o valor em faixas coloridas. Nos de 4 faixas, as duas primeiras são dígitos, a terceira é a quantidade de zeros e a quarta é a tolerância:

| Cor | Dígito | Zeros |
|-----|--------|-------|
| preto | 0 | nenhum |
| marrom | 1 | `0` |
| vermelho | 2 | `00` |
| laranja | 3 | `000` |
| amarelo | 4 | `0 000` |
| verde | 5 | `00 000` |
| azul | 6 | `000 000` |
| violeta | 7 | — |
| cinza | 8 | — |
| branco | 9 | — |
| dourado | — | divide por 10, ou tolerância de 5% |
| prateado | — | divide por 100, ou tolerância de 10% |

```text
vermelho  vermelho  marrom  dourado   →  2 2 0       =  220 ohms, 5%
marrom    preto     laranja dourado   →  1 0 000     =  10k, 5%
amarelo   violeta   vermelho dourado  →  4 7 00      =  4k7, 5%
```

- Resistores de 5 faixas, normalmente de 1%, têm três dígitos antes da faixa de zeros

- A faixa de tolerância fica um pouco separada das outras e indica o lado de leitura

> Na dúvida, meça com o multímetro na escala de resistência, com o resistor fora do circuito. Ler cores sob luz fraca é a principal causa de resistor trocado

---

**Valores comerciais**

Os resistores não existem em todos os valores. A série mais comum, a E12, repete os mesmos 12 números em cada década:

```text
10  12  15  18  22  27  33  39  47  56  68  82

exemplos: 220, 330, 470, 1k, 2k2, 4k7, 10k, 47k, 100k
```

- Quando a conta dá um valor que não existe, escolha o comercial mais próximo. Para limitar corrente, prefira o valor de cima, que deixa passar um pouco menos de corrente

- Os mais usados em projetos com microcontrolador são `220`, `330`, `1k`, `4k7` e `10k`

---

**Pull-up e pull-down**

Um pino configurado como entrada e ligado a nada fica **flutuando**, captando ruído e lendo `0` e `1` ao acaso. Um resistor ligado ao positivo (pull-up) ou ao GND (pull-down) define um nível padrão:

```text
pull-up: lê 1 solto, lê 0 com o botão apertado

3.3 V ──[ 10k ]──┬── pino
                 │
              [botão]
                 │
                GND
```

```text
pull-down: lê 0 solto, lê 1 com o botão apertado

3.3 V ──[botão]──┬── pino
                 │
              [ 10k ]
                 │
                GND
```

- O resistor é alto, normalmente `10k`, para que o botão apertado não crie um curto entre `3.3 V` e GND, só uma corrente pequena de `0.33 mA`

- Muitos microcontroladores têm resistores de pull internos, ativados por código, que dispensam o resistor externo em botões. Eles são fracos, perto de `45k` no ESP32, e em fios longos ou em barramentos como o I2C um resistor externo é mais confiável

> Pull-up é o padrão mais comum: o botão liga o pino ao GND, e o código trata `0` como apertado

---

**Resistor em série com o pino**

Um resistor entre o pino e o que ele aciona limita a corrente caso algo dê errado, como dois pinos ligados entre si ou uma ligação trocada:

| Uso | Valor típico | Por que |
|-----|--------------|---------|
| LED | de `100` a `1k` | limita a corrente do LED (ver `led.md`) |
| base de transistor | de `1k` a `4k7` | define a corrente de base (ver `../switching/transistor.md`) |
| gate de MOSFET | de `100` a `220` | limita o pico de corrente ao carregar o gate (ver `../switching/mosfet.md`) |
| proteção de entrada | de `1k` a `10k` | limita a corrente se chegar uma tensão acima do permitido |

---

**Trimpot**

O trimpot é um resistor variável pequeno, ajustado com uma chave de fenda e feito para ser regulado uma vez só. Ele aparece em muitos módulos:

- no módulo LCD, para o contraste

- no PIR, para a sensibilidade e o tempo

- no sensor IR de obstáculo, para a distância de detecção

- no step-down, para a tensão de saída

- no driver A4988, para a corrente do motor

> Os trimpots são frágeis e têm poucas voltas úteis. Gire devagar, sem força no fim do curso
