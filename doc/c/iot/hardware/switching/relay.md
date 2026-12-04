**Relé**

> conceito de eletrônica, vale para qualquer placa

O relé é uma chave mecânica acionada por um eletroímã, onde uma corrente pequena passando pela bobina puxa um contato metálico que liga ou desliga um circuito totalmente separado, permitindo que um microcontrolador controle cargas de corrente alta, de corrente alternada e até da rede elétrica, sem nenhuma ligação elétrica entre os dois lados

> O lado da bobina e o lado dos contatos não se tocam. O que liga os dois é só o movimento mecânico do contato, e é isso que permite controlar uma lâmpada de `220 V` com um sinal de `3.3 V`

---

**Contatos**

```text
          ┌──── NA (normalmente aberto)
COM ──────┤
          └──── NF (normalmente fechado)
```

| Contato | Bobina desligada | Bobina ligada |
|---------|------------------|---------------|
| `COM` (comum) | ligado ao NF | ligado ao NA |
| `NA` (`NO` em inglês) | aberto | fechado com o COM |
| `NF` (`NC` em inglês) | fechado com o COM | aberto |

- Para uma carga que liga quando o relé é acionado, use `COM` e `NA`

- Para uma carga que fica ligada e desliga quando o relé é acionado, use `COM` e `NF`

- Com o `NA`, se o microcontrolador travar ou perder energia, a carga fica desligada. É a escolha mais segura na maioria dos casos

---

**Especificações**

| Item | Valor típico do relé azul SRD-05VDC-SL-C |
|------|------------------------------------------|
| tensão da bobina | `5 V` |
| corrente da bobina | cerca de `70 mA` |
| contatos | `10 A` em `250 V` alternada, `10 A` em `30 V` contínua |
| tempo de acionamento | `5 ms` a `10 ms` |
| vida útil | cerca de 100 000 acionamentos com carga |

- A bobina puxa mais do que um GPIO aguenta, por isso precisa de um transistor e de um diodo flyback (ver `transistor.md` e `flyback-diode.md`)

- Cargas com motor, compressor ou lâmpada de LED com fonte puxam um pico muito maior na partida. Use um relé com folga, uma carga de `5 A` em um relé de `10 A`

> Relé não serve para PWM. Ele é lento demais, faz barulho a cada acionamento e se desgasta em poucas horas. Para controle de velocidade ou brilho, use um MOSFET (ver `mosfet.md`)

---

**Módulo relé**

O módulo relé junta tudo o que o relé solto precisa em uma placa: transistor, diodo flyback, LED indicador e, em muitos modelos, um optoacoplador:

```text
          ┌──────────────────────────────┐
VCC ──────┤ alimentação do lado lógico   │   NA ─┐
GND ──────┤                              │  COM ─┼── carga
IN  ──────┤ entrada de controle          │   NF ─┘
          │                              │
JD-VCC ───┤ alimentação da bobina        │
          └──────────────────────────────┘
```

- `VCC` e `GND`: alimentação do lado lógico, normalmente `5 V`

- `IN`: o sinal vindo do pino do microcontrolador, um por canal

- `JD-VCC`: só nos módulos com optoacoplador, alimentação separada da bobina. Um jumper liga `JD-VCC` ao `VCC` de fábrica

---

**Acionamento em nível baixo**

A maioria dos módulos com optoacoplador liga o relé com `0` na entrada, e não com `1`. Isso se chama ativo em nível baixo:

```text
VCC ──[ resistor ]──►|── IN ── pino
                   LED do optoacoplador

pino em 0  →  corrente passa pelo LED  →  relé liga
pino em 1  →  sem diferença de tensão  →  relé desliga
```

- No código, `0` liga e `1` desliga, o contrário do intuitivo

- Durante o boot do microcontrolador os pinos podem ficar em `0` por um instante, e o relé dá um clique. Escreva `1` no pino antes de configurá-lo como saída (ver `doc/c/iot/esp32/devices/relay.md`)

---

**Módulo de 5 V com pino de 3.3 V**

Com o módulo alimentado em `5 V` e o pino em `3.3 V`, o pino em `1` ainda deixa `5 - 3.3 = 1.7 V` sobre o LED do optoacoplador. Em alguns módulos, isso é suficiente para manter o relé ligado ou deixá-lo instável:

| Solução | Como |
|---------|------|
| separar as alimentações | remova o jumper JD-VCC, ligue `VCC` em `3.3 V` e `JD-VCC` em `5 V`. O LED trabalha em `3.3 V` e a bobina em `5 V` |
| módulo com seleção de nível | alguns módulos têm um jumper `H` e `L` para escolher ativo em nível alto, que funciona direto com `3.3 V` |
| módulo de `3.3 V` | relés com bobina de `3.3 V` ou módulos feitos para `3.3 V` |

> Teste o módulo antes de montar o projeto: escreva `1` no pino e confira se o relé realmente desliga e o LED do módulo apaga por completo

---

**Isolamento com JD-VCC**

Com o jumper removido e uma fonte separada ligada em `JD-VCC` e no GND dela, o lado da bobina fica eletricamente isolado do microcontrolador. O único elo é a luz dentro do optoacoplador:

- Nesse caso o GND da fonte da bobina **não** é ligado ao GND do microcontrolador

- Isso protege o microcontrolador dos ruídos da bobina e de falhas no lado da carga

---

**Rede elétrica**

Os contatos de um relé de `10 A` ligam lâmpadas, ventiladores e tomadas, mas a rede elétrica é perigosa:

- Monte com o circuito desligado da tomada, sempre

- As trilhas de baixo da placa do módulo ficam expostas com `127 V` ou `220 V`. Coloque o módulo em uma caixa, sem contato com a mesa ou com outras placas

- Use fios e bornes adequados para a corrente da carga, e um fusível no circuito da carga

> Se você nunca trabalhou com a rede elétrica, comece com cargas de baixa tensão, como uma fita de LED de `12 V` ou uma bomba de `5 V`, até dominar o circuito
