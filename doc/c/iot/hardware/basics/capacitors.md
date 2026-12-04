**Capacitores**

> conceito de eletrônica, vale para qualquer placa

O capacitor é o componente que guarda uma pequena quantidade de carga elétrica e a devolve rapidamente quando a tensão cai, e em circuitos com microcontrolador ele é usado principalmente para segurar a alimentação estável perto dos chips e dos motores, filtrar ruído e criar atrasos simples com um resistor

> Um capacitor se comporta como um pequeno reservatório de água ligado ao cano. Quando o consumo dá um pico, ele entrega a água guardada na hora, antes que a fonte, que está longe, consiga responder

---

**Tipos**

| Tipo | Faixa de valores | Polaridade | Uso |
|------|------------------|------------|-----|
| cerâmico | `10 pF` a `10 uF` | não tem | desacoplamento perto dos chips, filtro de ruído |
| eletrolítico | `1 uF` a `10 000 uF` | **tem** | reserva de energia para motores e servos, filtro de fonte |
| tântalo | `0.1 uF` a `470 uF` | **tem** | reserva compacta em placas |

- O eletrolítico é o cilindro com uma faixa marcando a perna negativa, que também é a mais curta

- O cerâmico é pequeno, normalmente uma pastilha amarela ou laranja, e pode ser ligado de qualquer lado

> Um eletrolítico ligado ao contrário ou acima da tensão máxima esquenta, estufa e pode estourar. Confira a faixa negativa antes de ligar

---

**Lendo o valor**

Eletrolíticos trazem o valor escrito por extenso, como `1000uF 16V`. Cerâmicos usam um código de três números, com o valor em picofarads:

```text
dois primeiros números = dígitos
terceiro número        = quantidade de zeros
resultado              = picofarads

104  →  10 e mais 4 zeros  =  100 000 pF    =  100 nF  =  0.1 uF
103  →  10 e mais 3 zeros  =  10 000 pF     =  10 nF
105  →  10 e mais 5 zeros  =  1 000 000 pF  =  1 uF
22   →  só dois números    =  22 pF
```

- A tensão escrita é o máximo que o capacitor aguenta. Escolha uma com pelo menos 1.5 vezes a tensão do circuito: em `5 V`, um de `10 V` ou `16 V`, em `12 V`, um de `25 V`

---

**Desacoplamento**

Todo chip puxa corrente em pulsos muito rápidos. O fio da fonte até ele tem resistência e indutância, e esses pulsos fazem a tensão no pino de alimentação oscilar. Um capacitor cerâmico de `100 nF` colado nos pinos de alimentação entrega esses pulsos:

```text
VCC ──┬────── pino VCC do chip
      │
    [100nF]   o mais perto possível do chip
      │
GND ──┴────── pino GND do chip
```

- Placas de desenvolvimento e módulos prontos já têm esses capacitores

- Em um circuito montado na protoboard com chips soltos, coloque um `100 nF` em cada chip

---

**Reserva para motores e servos**

Motores e servos puxam picos de corrente muito altos ao arrancar e ao mudar de direção. A tensão cai por um instante, e um microcontrolador na mesma fonte pode reiniciar. Um eletrolítico grande na entrada de energia do motor segura esses picos:

| Carga | Capacitor sugerido |
|-------|--------------------|
| servo pequeno (SG90) | `100 uF` a `470 uF` |
| servo MG996R | `470 uF` a `1000 uF` |
| driver A4988 | `100 uF` entre VMOT e GND, obrigatório |
| motor DC com ponte H | `100 uF` a `470 uF` na alimentação da ponte e `100 nF` nos terminais do motor |
| entrada de uma placa com Wi-Fi | `100 uF` a `470 uF` |

- O capacitor fica o mais perto possível da carga, com fios curtos

- Um cerâmico de `100 nF` soldado direto nos terminais de um motor DC reduz o ruído elétrico das escovas

> O reinício do ESP32 por queda de tensão aparece no monitor como `Brownout detector was triggered`. A causa quase sempre é motor, servo ou Wi-Fi puxando corrente de uma fonte fraca, e a solução é fonte separada e capacitor de reserva (ver `power-supply.md`)

---

**Filtro RC e debounce**

Um resistor e um capacitor juntos fazem a tensão mudar devagar, em um tempo previsível chamado constante de tempo:

```text
tau = R * C        em segundos, com R em ohms e C em farads

10k e 100 nF  →  tau = 10000 * 0.0000001 = 0.001 s = 1 ms
```

- Depois de `1 tau` o capacitor está com cerca de 63% da tensão final, e depois de `5 tau` está praticamente carregado

- Ligado no pino de um botão, o capacitor absorve as oscilações rápidas do contato e reduz o bounce (ver `../sensors/buttons.md`)

- Na saída de um PWM, o filtro RC transforma o sinal liga e desliga em uma tensão média

---

**Segurança**

- Capacitores grandes continuam carregados depois que o circuito é desligado. Em `5 V` e `12 V` isso não é perigoso, mas um curto nos terminais faz faísca

- Capacitores de fontes ligadas na rede elétrica guardam tensões perigosas por minutos. Não abra fontes chaveadas
