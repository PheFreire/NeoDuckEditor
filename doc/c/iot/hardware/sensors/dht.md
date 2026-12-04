**Sensor DHT de temperatura e umidade**

> conceito de eletrônica, vale para qualquer placa

O DHT11 e o DHT22 são sensores de temperatura e umidade do ar que se comunicam por um único fio de dados, em um protocolo próprio onde o microcontrolador pede uma leitura e o sensor responde com 40 bits codificados pela duração de cada pulso, o que exige medir tempos na casa dos microssegundos

---

**DHT11 e DHT22**

| Item | DHT11 (azul) | DHT22 ou AM2302 (branco) |
|------|--------------|--------------------------|
| temperatura | 0 a 50 graus | -40 a 80 graus |
| precisão da temperatura | 2 graus para mais ou para menos | 0.5 grau para mais ou para menos |
| umidade | 20% a 90% | 0% a 100% |
| precisão da umidade | 5% para mais ou para menos | 2% a 5% para mais ou para menos |
| resolução | 1 grau, 1% | 0.1 grau, 0.1% |
| intervalo entre leituras | pelo menos `1 s` | pelo menos `2 s` |
| alimentação | `3.3 V` a `5.5 V` | `3.3 V` a `6 V` |

- O DHT22 é bem mais preciso e cobre temperaturas negativas. O DHT11 serve para indicação geral

- Ler antes do intervalo mínimo devolve o valor anterior ou falha

---

**Ligação**

```text
módulo de 3 pinos     sensor solto de 4 pinos

VCC ── 3.3 V          1 VCC ── 3.3 V
DATA ── pino          2 DATA ── pino, com 10k para o VCC
GND ── GND            3 não usado
                      4 GND ── GND
```

- O fio de dados precisa de um resistor de pull-up, de `4k7` a `10k`, para o VCC. Os módulos de 3 pinos já têm esse resistor na placa

- Alimentado em `3.3 V`, o sinal fica no nível do pino. Em fios longos, acima de `1 m`, o `5 V` dá mais estabilidade, mas aí o sinal sobe para `5 V` e precisa de conversão de nível

---

**Protocolo**

O mesmo fio é usado nos dois sentidos. O microcontrolador fala primeiro e depois solta o fio para o sensor responder:

```text
microcontrolador              sensor
▔▔▔▔▁▁▁▁▁▁▁▁▁▁▁▁▔▔▔▔        ▁▁▁▁▁▁▔▔▔▔▔▔   bit  bit  bit ...
    ◄── início ──►  20 a 40 us  80 us 80 us
```

| Etapa | Quem controla | Duração |
|-------|---------------|---------|
| sinal de início | microcontrolador põe o fio em baixo | pelo menos `18 ms` no DHT11, `1 ms` a `10 ms` no DHT22 |
| espera | microcontrolador solta o fio, o pull-up leva para alto | `20 us` a `40 us` |
| resposta | sensor põe o fio em baixo e depois em alto | `80 us` e `80 us` |
| cada bit | sensor, `50 us` em baixo seguido de um tempo em alto | alto de `26 us` a `28 us` → bit `0`, alto de `70 us` → bit `1` |
| fim | sensor solta o fio | — |

- O valor do bit está só na **duração do nível alto**. Um alto acima de cerca de `50 us` é `1`

- O pino do microcontrolador precisa trabalhar em modo open drain, ou alternar entre saída e entrada, para soltar o fio

---

**Os 40 bits**

| Byte | DHT11 | DHT22 |
|------|-------|-------|
| 1 | umidade, parte inteira | umidade, byte alto |
| 2 | umidade, parte decimal (normalmente 0) | umidade, byte baixo |
| 3 | temperatura, parte inteira | temperatura, byte alto, o bit 7 é o sinal |
| 4 | temperatura, parte decimal | temperatura, byte baixo |
| 5 | checksum | checksum |

```text
DHT22: 0x02 0x8C 0x01 0x5F 0xEE

umidade     = 0x028C = 652  →  65.2%
temperatura = 0x015F = 351  →  35.1 graus
checksum    = (0x02 + 0x8C + 0x01 + 0x5F) & 0xFF = 0xEE  →  confere
```

- No DHT22, os valores vêm multiplicados por 10. Com o bit 7 do byte 3 ligado, a temperatura é negativa

- O checksum é a soma dos 4 primeiros bytes, guardando só os 8 bits de baixo. Uma leitura com checksum errado é descartada

---

**Por que o DHT é difícil de ler**

- A diferença entre `0` e `1` é de cerca de `40 us`. Uma interrupção do sistema ou uma troca de task no meio da leitura atrasa a medição e corrompe os bits

- Em um microcontrolador com sistema operacional de tempo real e Wi-Fi, ler o pino em loop é pouco confiável. O certo é um periférico que mede os pulsos por hardware, como o RMT do ESP32 (ver `doc/c/iot/esp32/devices/dht.md`)

> Sensores de temperatura e umidade com I2C, como o AHT20, o SHT31 e o BME280, são mais precisos e muito mais fáceis de ler, usando o barramento I2C comum. Para projetos novos, eles costumam ser a melhor escolha
