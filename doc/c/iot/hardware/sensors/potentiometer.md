**Potenciômetro**

> conceito de eletrônica, vale para qualquer placa

O potenciômetro é um resistor com três terminais e um contato deslizante movido pelo eixo, que forma um divisor de tensão ajustável, e com as pontas ligadas em `3.3 V` e GND o terminal do meio entrega uma tensão de `0 V` até `3.3 V` conforme a posição do eixo, lida por uma entrada analógica

```text
3.3 V ── terminal 1 ──┐
                      [ pista resistiva ]
GND ──── terminal 3 ──┘        ▲
                               │
         terminal 2 (cursor) ──┴── pino do ADC

eixo em uma ponta   →  0 V
eixo no meio        →  1.65 V
eixo na outra ponta →  3.3 V
```

---

> Alimente o potenciômetro com a mesma tensão máxima que o pino aceita. Em um microcontrolador de `3.3 V`, nunca ligue as pontas em `5 V`, porque o cursor pode chegar a `5 V` no pino

> Trocar o terminal 1 com o 3 inverte o sentido da leitura, sem nenhum outro efeito

---

**Valor e tipo**

| Marcação | Significado |
|----------|-------------|
| `B10K` | `10k` de ponta a ponta, curva linear |
| `A10K` | `10k`, curva logarítmica, usada em volume de áudio |
| `C10K` | `10k`, curva logarítmica inversa |

- Para leituras por ADC, use sempre o **linear** (`B`). Com o logarítmico, metade do giro muda só uma pequena parte da tensão

- O valor total não muda a tensão no cursor. Use de `1k` a `100k`. O `10k` é o padrão: puxa só `0.33 mA` e é baixo o bastante para o ADC ler sem ruído

---

**Leitura no ADC**

- Com 12 bits, a leitura vai de `0` a `4095`. O ESP32 não é perfeitamente linear e não chega a `4095` exatos nas pontas

- A leitura oscila alguns valores parada. Fazer a média de várias leituras ou ignorar mudanças menores que um limite deixa o valor estável

- O ADC do ESP32 tem sua própria calibração e atenuação (ver `doc/c/iot/esp32/adc/adc.md`)

---

**Usos comuns**

| Uso | O que o código faz com a leitura |
|-----|----------------------------------|
| velocidade de motor | converte `0` a `4095` em duty do PWM |
| ângulo de servo | converte em `0` a `180` graus |
| ajuste de limite | compara a leitura de um sensor com o valor do potenciômetro |
| brilho | converte em duty do PWM de um LED |

> O trimpot é o mesmo componente em tamanho menor, feito para ajuste fixo com chave de fenda, e não para ser girado com frequência (ver `../basics/resistors.md`)
