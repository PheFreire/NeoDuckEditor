**Sensor ultrassônico**

> conceito de eletrônica, vale para qualquer placa

O sensor ultrassônico HC-SR04 mede distância emitindo um pulso de som de `40 kHz`, inaudível, e medindo quanto tempo o eco leva para voltar depois de bater em um objeto, entregando esse tempo como a largura de um pulso no pino ECHO, que o microcontrolador mede e converte em centímetros

```text
TRIG  ▁▔▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁   pulso de 10 us enviado pelo microcontrolador
         │
         └─ o módulo emite 8 ciclos de 40 kHz
ECHO  ▁▁▁▁▔▔▔▔▔▔▔▔▔▔▔▔▔▁▁▁▁▁▁▁▁▁   alto do envio até a volta do eco
          ◄── tempo de ida e volta ──►
```

---

**Ligação**

| Pino | Ligação |
|------|---------|
| `VCC` | `5 V` |
| `TRIG` | pino de saída do microcontrolador, direto |
| `ECHO` | pino de entrada, **com divisor de tensão** |
| `GND` | GND |

```text
ECHO (5 V) ──[ 1k ]──┬──[ 2k ]── GND
                     │
                pino de entrada
```

- O HC-SR04 trabalha em `5 V` e o ECHO sai em `5 V`. Ligado direto, ele passa do limite de um pino de `3.3 V` (ver `../basics/level-shifting.md`)

- O TRIG aceita `3.3 V` como nível alto

- A versão **HC-SR04P** e a **RCWL-1601** funcionam alimentadas em `3.3 V`, e aí o ECHO sai em `3.3 V` e dispensa o divisor

---

**Calculando a distância**

O som anda cerca de `343 m/s` no ar a 20 graus, que é `0.0343 cm` por microssegundo. O tempo medido é de ida e volta, então divide por dois:

```text
distância em cm = tempo em us * 0.0343 / 2
                = tempo em us / 58
```

```text
ECHO em alto por 1160 us

distância = 1160 / 58 = 20 cm
```

| Item | Valor |
|------|-------|
| alcance | `2 cm` a `400 cm` |
| precisão | cerca de `3 mm` em condições boas |
| ângulo de medição | cerca de 15 graus |
| intervalo entre medições | pelo menos `60 ms` |
| ECHO sem eco | fica em alto por cerca de `38 ms` e desiste |

- O tempo máximo útil é de cerca de `23 ms`, que corresponde a `4 m`. Acima disso, trate como fora de alcance

- Medir de novo antes de `60 ms` faz o eco da medição anterior ser confundido com o da nova

---

**Temperatura**

A velocidade do som muda com a temperatura do ar, cerca de `0.6 m/s` por grau:

```text
velocidade em m/s = 331.3 + 0.606 * temperatura em graus
```

- Entre 10 e 35 graus, a diferença na distância fica em torno de 4%

- Com um sensor de temperatura no mesmo projeto, o código pode corrigir a conta

---

**Limitações**

- Superfícies macias, como tecido, espuma e cortinas, absorvem o som e o eco não volta

- Superfícies inclinadas desviam o eco para longe do sensor

- Objetos finos, como uma haste ou um fio, refletem pouco e podem não ser vistos

- Dois sensores ultrassônicos medindo ao mesmo tempo um ouvem o eco do outro. Alterne as medições

- O sensor mede o objeto mais próximo dentro do cone de 15 graus, não um ponto exato

---

**Medindo a largura do pulso**

A largura do ECHO vai de centenas de microssegundos a dezenas de milissegundos. Três formas de medir:

| Forma | Como |
|-------|------|
| espera ativa | o código fica lendo o pino até ele mudar. Simples, mas trava a CPU durante a medição |
| interrupção nas duas bordas | guarda o tempo na subida e calcula a diferença na descida. Não trava a CPU |
| periférico de captura | um periférico mede o pulso sozinho, como o RMT do ESP32 |

> A forma com interrupção, usando o relógio de microssegundos do sistema, está em `doc/c/iot/esp32/devices/ultrasonic.md`
