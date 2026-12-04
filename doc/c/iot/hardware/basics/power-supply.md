**Alimentação**

> conceito de eletrônica, vale para qualquer placa

A alimentação é a parte do projeto que entrega a tensão e a corrente que cada componente precisa, e decidir de onde vem a energia de cada parte, a placa, os sensores, os motores e os servos, é o que separa um circuito estável de um que reinicia sozinho, esquenta ou queima o regulador da placa

---

**Orçamento de corrente**

O primeiro passo é somar a corrente máxima de tudo que fica ligado em cada tensão:

| Componente | Tensão | Corrente típica | Corrente de pico |
|------------|--------|-----------------|------------------|
| placa ESP32 | `5 V` pelo USB ou VIN | `80 mA` | `250 mA` com Wi-Fi |
| display LCD com luz de fundo | `5 V` | `20 mA` a `80 mA` | — |
| relé de `5 V` (cada) | `5 V` | `70 mA` a `90 mA` | — |
| sensores (PIR, DHT, IR, ultrassônico) | `3.3 V` ou `5 V` | `1 mA` a `15 mA` cada | — |
| cartão SD | `3.3 V` | `20 mA` | `100 mA` gravando |
| HC-05 | `5 V` | `30 mA` a `40 mA` | — |
| servo SG90 | `5 V` | `100 mA` | `700 mA` |
| servo MG996R | `5 V` a `6 V` | `500 mA` | `2.5 A` travado |
| motor de passo NEMA 17 com A4988 | `12 V` | `0.5 A` a `1.5 A` | — |
| motor DC pequeno com ponte H | `6 V` a `12 V` | `200 mA` | `1 A` a `2 A` na partida |

- A fonte precisa entregar a soma dos picos que podem acontecer ao mesmo tempo, com pelo menos 30% de folga

- Uma fonte trabalhando no limite esquenta, e a tensão dela cai quando o consumo sobe

---

**De onde vem a energia da placa**

Uma placa de desenvolvimento como a ESP32 DevKit tem um regulador que transforma `5 V` em `3.3 V`:

```text
USB (5 V) ──┬── pino 5V / VIN
            │
        [regulador] ── pino 3V3 ── chip ESP32
            │
           GND
```

| Pino | O que é | Pode alimentar |
|------|---------|----------------|
| `5V` ou `VIN` | ligado direto no `5 V` do USB, ou entrada de `5 V` quando não há USB | sensores e módulos de `5 V` de baixo consumo |
| `3V3` | a saída do regulador da placa | sensores de `3.3 V` de baixo consumo, até cerca de `200 mA` somando tudo |
| `GND` | o terra comum | — |

- O regulador da placa, normalmente um AMS1117, aguenta pouco e já alimenta o próprio ESP32 com o Wi-Fi

- Pelo USB do computador chegam cerca de `500 mA`. Isso alimenta a placa e alguns sensores, mas não motores

> Nunca alimente servos, motores, relés em quantidade ou fitas de LED pelos pinos `3V3` ou `5V` da placa. O pico de corrente derruba a tensão do chip e o ESP32 reinicia com `Brownout detector was triggered`

---

**Fonte chaveada**

A fonte chaveada transforma a tensão da tomada em uma tensão contínua fixa, como `5 V` ou `12 V`, com bom rendimento e pouco calor:

| Tipo | Uso |
|------|-----|
| carregador USB de `5 V` | placa e módulos de baixo consumo, `1 A` a `3 A` |
| fonte de `5 V` com bornes, tipo colmeia | servos, fitas de LED, vários relés, `5 A` a `10 A` |
| fonte de `12 V` com plug P4 | motor de passo, motor DC, fita de LED de `12 V`, `1 A` a `5 A` |
| fonte de `12 V` com bornes, tipo colmeia | vários motores, `5 A` a `30 A` |

- O valor de corrente da fonte é o **máximo** que ela entrega. Uma fonte de `12 V 5 A` alimentando um motor que puxa `1 A` entrega só `1 A`, a carga decide quanto consome

- A tensão precisa ser a certa. Uma fonte de `12 V` em um servo de `6 V` queima o servo

- Fontes tipo colmeia têm os bornes `L` e `N` para a rede elétrica e `V+` e `V-` para a saída. O lado da rede é perigoso e precisa de montagem isolada

> Fontes de colmeia ligadas na tomada expõem `127 V` ou `220 V` nos bornes de entrada. Ligue com cabo de força com plugue, bornes cobertos e a fonte dentro de uma caixa. Na dúvida, prefira fontes fechadas com plug

---

**Conversor step-down**

O conversor step-down (buck), como os módulos LM2596 e MP1584, baixa uma tensão contínua para outra menor com bom rendimento. Ele permite usar uma única fonte de `12 V` para tudo:

```text
fonte 12 V ──┬── motor de passo (A4988, VMOT)
             │
             └── step-down ajustado para 5 V ──┬── VIN da placa ESP32
                                              ├── servos
                                              └── relés
```

| Módulo | Entrada | Saída | Corrente |
|--------|---------|-------|----------|
| LM2596 | `4.5 V` a `40 V` | ajustável de `1.25 V` a `37 V` | até `2 A` contínuos, `3 A` com dissipador |
| MP1584 | `4.5 V` a `28 V` | ajustável de `0.8 V` a `20 V` | até `2 A` contínuos, módulo pequeno |
| XL4015 | `8 V` a `36 V` | ajustável de `1.25 V` a `32 V` | até `5 A` com dissipador |

- A saída é ajustada no trimpot do módulo. Muitos saem de fábrica com a saída igual à entrada

- A saída precisa ser pelo menos `1.5 V` a `2 V` menor que a entrada para regular

> Ajuste a tensão **antes** de ligar a carga: ligue só a entrada, meça a saída com o multímetro e gire o trimpot até chegar no valor. Um step-down esquecido em `12 V` queima a placa no primeiro uso

---

**Step-down e regulador linear**

| Característica | Step-down (chaveado) | Regulador linear (AMS1117, 7805) |
|----------------|----------------------|----------------------------------|
| rendimento | 80% a 95% | a sobra de tensão vira calor |
| calor | pouco | muito quando a diferença de tensão é grande |
| ruído | gera ruído de chaveamento | saída limpa |
| uso | baixar `12 V` para `5 V` com corrente | baixar `5 V` para `3.3 V` com pouca corrente |

```text
regulador linear de 12 V para 5 V com 1 A

calor = (12 - 5) * 1 = 7 W    esquenta muito, precisa de um dissipador grande

step-down de 12 V para 5 V com 1 A, rendimento de 85%

calor = 5 W / 0.85 - 5 W = 0.9 W
```

---

**GND comum**

Quando duas fontes alimentam partes de um mesmo circuito que trocam sinais, os GND das duas precisam estar ligados:

```text
fonte 5 V (servos) ── V+ ── servo (vermelho)
                    └ V- ─┬─ servo (marrom)
                          │
placa ESP32 ────── GND ───┘
                   GPIO 18 ─── servo (sinal)
```

- O sinal de controle é medido em relação ao GND. Sem o GND comum, o servo vê o sinal flutuando e se move ao acaso, ou nem se move

- Só os GND são ligados. Os positivos de fontes diferentes nunca são ligados entre si

- A exceção são circuitos isolados de propósito, como o lado da bobina de um módulo relé com o jumper JD-VCC removido (ver `../switching/relay.md`)

---

**Fios e conexões**

| Corrente | Fio |
|----------|-----|
| até `1 A` | jumper comum de protoboard |
| `1 A` a `3 A` | fio de `0.5 mm2` a `0.75 mm2` com bornes |
| `3 A` a `10 A` | fio de `1 mm2` a `1.5 mm2` com bornes ou solda |

- Mantenha os fios de motor longe dos fios de sinal, e os fios de alimentação de motores curtos

- Mau contato em fio de alta corrente esquenta e derrete o borne. Aperte bem os parafusos

> Uma alimentação mal dimensionada é a causa mais comum de problemas que parecem de software: reinícios aleatórios, leituras de sensor erradas e Wi-Fi que cai quando um motor liga
