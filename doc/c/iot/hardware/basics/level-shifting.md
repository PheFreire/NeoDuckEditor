**Conversão de nível lógico**

> conceito de eletrônica, vale para qualquer placa

A conversão de nível lógico é o que permite um microcontrolador de `3.3 V` conversar com módulos de `5 V` sem queimar os pinos, baixando os sinais que chegam em `5 V` e, quando preciso, elevando os sinais que saem em `3.3 V` para um nível que o módulo reconheça como alto

> O nível lógico é a tensão que representa `1` e `0` em um fio. Um chip de `3.3 V` coloca `3.3 V` para `1`, e um chip de `5 V` coloca `5 V`. A tensão do sinal não tem relação com a tensão da alimentação do módulo, alguns módulos alimentados em `5 V` trabalham com sinais de `3.3 V`

---

**Os dois sentidos**

| Sentido | Problema | Solução |
|---------|----------|---------|
| `5 V` saindo do módulo para o pino de `3.3 V` | a tensão passa do limite do pino e pode queimá-lo | divisor de tensão ou conversor de nível |
| `3.3 V` saindo do pino para o módulo de `5 V` | o módulo pode não reconhecer `3.3 V` como nível alto | quase sempre funciona direto, senão conversor de nível |

- O primeiro sentido é o perigoso: um pino de `3.3 V` não aceita `5 V`. O máximo fica perto de `3.6 V`

- O segundo sentido só pode falhar, sem queimar nada

---

**Quando 3.3 V é reconhecido como alto**

Cada chip tem uma tensão mínima para entender o nível alto, chamada `VIH` na folha de dados:

| Tipo de entrada do módulo de 5 V | VIH | 3.3 V funciona |
|----------------------------------|-----|----------------|
| TTL (a maioria dos módulos, L298N, A4988, relé com optoacoplador) | `2.0 V` | sim |
| CMOS de 5 V (`0.7 * 5 V`) | `3.5 V` | não garantido, pode falhar |

- A maioria dos módulos para hobby aceita `3.3 V` direto nas entradas de controle

- Quando um módulo funciona às vezes e às vezes não, a entrada dele pode ser CMOS. Um conversor de nível resolve

---

**Divisor de tensão**

Para sinais que vão só do módulo para o pino, como o ECHO do ultrassônico ou o TX de um módulo serial de `5 V`, dois resistores bastam:

```text
saída do módulo (5 V) ──[ 1k ]──┬──[ 2k ]── GND
                                │
                           pino de 3.3 V
```

> O divisor é unidirecional e funciona bem até algumas centenas de kHz. A conta e a escolha dos resistores estão em `voltage-divider.md`

---

**Conversor de nível bidirecional**

O módulo conversor de nível, normalmente com 4 canais e um MOSFET BSS138 em cada um, converte nos dois sentidos pelo mesmo fio. É o indicado para I2C:

```text
          ┌──────────────────┐
3.3 V ────┤ LV          HV   ├──── 5 V
GND ──────┤ GND         GND  ├──── GND
pino A ───┤ LV1         HV1  ├──── sinal do módulo A
pino B ───┤ LV2         HV2  ├──── sinal do módulo B
          └──────────────────┘
```

- `LV` recebe a tensão do lado baixo, `3.3 V`, e `HV` a do lado alto, `5 V`. Os dois lados precisam ser alimentados

- Cada canal liga um pino de `3.3 V` a um sinal de `5 V`, e funciona nos dois sentidos

- Ele é feito para sinais lentos e médios, como I2C e UART. Para sinais muito rápidos, como SPI em alta velocidade, existem chips dedicados como o `74HCT125` (só sobe o nível) e o `TXS0108E`

---

**Módulos I2C de 5 V**

Barramentos I2C usam resistores de pull-up até a tensão de alimentação do módulo. Um módulo alimentado em `5 V` com pull-ups na própria placa coloca `5 V` nos pinos SDA e SCL do microcontrolador:

- O adaptador I2C do display LCD (PCF8574) e alguns módulos RTC têm pull-ups de `4k7` ou `10k` ligados ao `5 V`

- O caminho seguro é um conversor de nível bidirecional entre o barramento de `3.3 V` e o de `5 V`

- Outra solução é remover os resistores de pull-up da placa do módulo e deixar só os pull-ups do lado de `3.3 V`

> Muita gente liga esses módulos direto e funciona, porque a corrente que passa pelo pull-up de `10k` é pequena. Mesmo assim o pino trabalha acima do limite, e o certo é converter o nível

---

**Módulos que já resolvem o problema**

Alguns módulos aceitam alimentação de `5 V` mas trabalham com sinais de `3.3 V`, ou o contrário:

| Módulo | Situação |
|--------|----------|
| HC-05 | alimentado em `5 V`, sinais em `3.3 V`, liga direto |
| cartão SD com regulador | alimentado em `5 V`, tem conversor na placa, aceita `3.3 V` |
| HC-SR04 | `5 V` no ECHO, precisa de divisor. A versão HC-SR04P funciona em `3.3 V` |
| PIR HC-SR501 | alimentado em `5 V`, saída em `3.3 V`, liga direto |
| DHT11, DHT22 | funcionam alimentados em `3.3 V`, e aí o sinal também é `3.3 V` |

> Antes de ligar um módulo novo, meça com o multímetro a tensão de cada saída dele com o módulo alimentado e sem o microcontrolador ligado
