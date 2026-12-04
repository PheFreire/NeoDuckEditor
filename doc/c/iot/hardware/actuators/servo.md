**Servo motor**

> conceito de eletrônica, vale para qualquer placa

O servo motor é um motor DC com redução de engrenagens, um potenciômetro ligado ao eixo e um circuito de controle dentro da mesma caixa, que lê a largura de um pulso recebido a cada 20 ms e gira o eixo até a posição correspondente, mantendo essa posição com força enquanto o pulso continuar chegando

> O servo não recebe "quanto girar", recebe "para qual ângulo ir". O circuito interno compara o ângulo pedido com o que o potenciômetro do eixo informa e liga o motor até os dois coincidirem

---

**Fios**

| Cor | Função |
|-----|--------|
| marrom ou preto | GND |
| vermelho | alimentação, `4.8 V` a `6 V` na maioria |
| laranja, amarelo ou branco | sinal de controle |

---

**Sinal de controle**

```text
período de 20 ms (50 Hz)

1.0 ms  ▔▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁   0 graus
1.5 ms  ▔▔▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁   90 graus
2.0 ms  ▔▔▔▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁   180 graus
```

- A frequência é de `50 Hz`, um pulso a cada `20 ms`. O que define o ângulo é só a largura do pulso

- A faixa nominal é de `1 ms` a `2 ms`, mas muitos servos usam de `0.5 ms` a `2.5 ms` para chegar nos 180 graus. Teste cada modelo aos poucos

- O sinal de `3.3 V` é aceito pela grande maioria dos servos, mesmo alimentados em `5 V`

> Pedir um ângulo além do limite mecânico deixa o motor forçando contra o batente. O servo esquenta, puxa a corrente máxima e as engrenagens se desgastam. Se o servo zumbe parado em uma ponta, diminua a faixa

---

**SG90 e MG996R**

| Item | SG90 (servo comum, azul) | MG996R |
|------|--------------------------|--------|
| engrenagens | plástico | metal |
| torque | cerca de `1.8 kg.cm` | cerca de `10 kg.cm` em `6 V` |
| tensão | `4.8 V` a `6 V` | `4.8 V` a `7.2 V` |
| corrente parado | `10 mA` | `10 mA` |
| corrente se movendo | `100 mA` a `250 mA` | `500 mA` a `900 mA` |
| corrente travado (stall) | cerca de `700 mA` | cerca de `2.5 A` |
| velocidade | `0.1 s` para 60 graus | `0.17 s` para 60 graus |

- O torque em `kg.cm` diz quanto peso o servo levanta a `1 cm` do eixo. A `5 cm` do eixo, o MG996R levanta cerca de `2 kg`

- O MG996R tem folga nas engrenagens e precisão de poucos graus. Para posições muito precisas, use servos digitais de melhor qualidade

---

**Alimentação**

O servo é o componente que mais causa reinícios em projetos com microcontrolador:

```text
fonte 5 V 3 A ──┬── vermelho do servo
                │
              [470uF]
                │
GND da fonte ───┴── marrom do servo ── GND do microcontrolador

GPIO ──────────────── laranja do servo
```

- Um SG90 sem carga funciona pelo `5V` da placa de desenvolvimento pelo USB, mas qualquer esforço já derruba a tensão

- O MG996R **sempre** precisa de fonte separada, com pelo menos `2 A` por servo que pode travar ao mesmo tempo, e GND comum com o microcontrolador

- Um eletrolítico de `470 uF` a `1000 uF` entre o vermelho e o marrom, perto do servo, segura os picos de partida (ver `../basics/capacitors.md`)

- Fontes de `6 V` dão mais torque e velocidade ao MG996R. Acima de `7.2 V` ele queima

> Sintomas de alimentação fraca: o servo treme, vai para posições erradas, o microcontrolador reinicia com `Brownout detector was triggered` ou o Wi-Fi cai quando o servo se move

---

**Comportamento**

- Ao ligar, o servo vai para a posição do primeiro pulso recebido de uma vez, com velocidade máxima. Para evitar um tranco, envie primeiro o ângulo em que ele já deve estar

- Enquanto recebe pulsos, o servo segura a posição com força. Sem pulsos, ele fica solto e pode ser girado com a mão

- Para movimentos suaves, mude o ângulo em passos pequenos ao longo do tempo, como 1 grau a cada `10 ms` a `20 ms`

- Tremidas pequenas parado vêm de ruído no sinal ou de alimentação instável, e não do código

---

**Servo de rotação contínua**

Existe uma versão de servo, como o MG996R 360 e o FS90R, sem limite mecânico e sem potenciômetro de posição. O mesmo pulso controla a **velocidade**, e não o ângulo:

| Pulso | Movimento |
|-------|-----------|
| `1.5 ms` | parado |
| abaixo de `1.5 ms` | gira para um lado, mais rápido quanto menor |
| acima de `1.5 ms` | gira para o outro lado, mais rápido quanto maior |

> O ponto exato de parada varia em cada servo e às vezes tem um trimpot de ajuste. No ESP32, o pulso vem do LEDC em `50 Hz` (ver `doc/c/iot/esp32/devices/servo.md`)
