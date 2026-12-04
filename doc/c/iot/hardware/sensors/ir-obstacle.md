**Sensor IR de obstáculo**

> conceito de eletrônica, vale para qualquer placa

O sensor infravermelho de obstáculo, como o módulo FC-51, tem um LED emissor e um receptor infravermelho lado a lado, e quando um objeto próximo reflete a luz do emissor de volta para o receptor um comparador muda a saída digital, indicando que existe algo à frente dentro de uma distância ajustada no trimpot

```text
emissor ──►  )))  ────►  objeto
                           │
receptor ◄── ))) ◄─────────┘  luz refletida
```

---

**Módulo FC-51**

| Item | Valor |
|------|-------|
| alimentação | `3.3 V` a `5 V` |
| saída | digital, **nível baixo com obstáculo** |
| alcance | `2 cm` a `30 cm`, ajustável |
| LEDs indicadores | um de alimentação e um que acende ao detectar |

```text
VCC ── 3.3 V
GND ── GND
OUT ── pino do microcontrolador
```

- Alimentado em `3.3 V`, a saída fica dentro do limite do pino

- A saída é ativa em nível baixo: `0` significa obstáculo, `1` significa caminho livre

---

**Ajuste**

1. Coloque um objeto na distância em que quer detectar

2. Gire o trimpot até o LED de detecção acender

3. Afaste o objeto e confira se o LED apaga

> O LED de detecção do módulo permite ajustar sem nenhum código. Faça o ajuste antes de ligar no microcontrolador

---

**Limitações**

| Situação | Resultado |
|----------|-----------|
| superfície branca ou clara | detecta mais longe |
| superfície preta ou fosca | reflete pouco, detecta bem mais perto ou não detecta |
| vidro, espelho em ângulo | a luz não volta para o receptor |
| sol direto ou lâmpada incandescente | o infravermelho do ambiente confunde o receptor |

- O sensor não mede distância, só diz se existe algo mais perto que o limite

- Para medir a distância, use o sensor ultrassônico (ver `ultrasonic.md`)

---

**Seguidor de linha**

O mesmo princípio, com o sensor virado para o chão, distingue uma linha preta de um piso claro, porque o preto reflete pouco:

- Linha preta: a saída fica em `1`, nada refletiu

- Piso claro: a saída fica em `0`

> No código, a saída é lida como um botão ativo em nível baixo (ver `doc/c/iot/esp32/devices/digital-sensors.md`)
