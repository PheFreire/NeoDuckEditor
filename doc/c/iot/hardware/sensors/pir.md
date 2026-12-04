**Sensor de movimento PIR**

> conceito de eletrônica, vale para qualquer placa

O sensor PIR (passive infrared) detecta movimento percebendo a variação da radiação infravermelha que corpos quentes, como pessoas e animais, emitem ao atravessar o campo de visão, e o módulo HC-SR501 entrega isso como uma saída digital que fica em nível alto por um tempo ajustável a cada movimento detectado

> O PIR é passivo: ele não emite nada, só recebe. E ele detecta **mudança**. Uma pessoa parada na frente dele deixa de ser detectada depois de alguns segundos

---

**HC-SR501**

| Item | Valor |
|------|-------|
| alimentação | `4.5 V` a `20 V`, normalmente `5 V` |
| saída | `3.3 V` em nível alto, `0 V` em nível baixo |
| alcance | até cerca de `7 m`, ajustável |
| ângulo | cerca de 110 graus |
| tempo em alto | de `3 s` a cerca de `300 s`, ajustável |
| consumo | menos de `0.1 mA` |

```text
VCC ── 5 V
OUT ── pino do microcontrolador, direto
GND ── GND
```

- A saída já é de `3.3 V` mesmo com o módulo em `5 V`, e liga direto no pino

- A ordem dos pinos muda entre versões. Tire a lente branca para ver as marcações na placa

---

**Ajustes**

| Ajuste | Função |
|--------|--------|
| trimpot de sensibilidade (`Sx`) | o alcance da detecção. No sentido horário aumenta |
| trimpot de tempo (`Tx`) | quanto tempo a saída fica em alto depois de detectar. No sentido horário aumenta |
| jumper `H` | redisparo: movimentos durante o tempo em alto renovam o tempo |
| jumper `L` | disparo único: a saída cai depois do tempo, mesmo com movimento |

- Para uso com microcontrolador, deixe o tempo no mínimo, cerca de `3 s`, e o jumper em `H`. O código decide por quanto tempo manter a luz acesa

- Depois que a saída cai, o sensor fica cerca de `3 s` sem detectar nada, um bloqueio interno

---

**Aquecimento**

Ao ser ligado, o PIR precisa de **30 a 60 segundos** para se estabilizar. Durante esse tempo a saída sobe e desce sozinha:

- Ignore as leituras no primeiro minuto depois de ligar

- Sem saber disso, parece que o sensor está com defeito ou o código está errado

---

**Falsos disparos**

- Correntes de ar quente, como de ar-condicionado, aquecedor ou sol entrando pela janela, disparam o sensor

- Ruído elétrico na alimentação, como de um relé ou do Wi-Fi do ESP32 muito perto, também. Afaste o sensor da antena e use alimentação estável

- O sensor detecta melhor quem atravessa o campo de visão do que quem caminha direto em direção a ele

> Na prática, a saída do PIR é tratada como a de um botão: entrada digital, por leitura periódica ou por interrupção na borda de subida (ver `doc/c/iot/esp32/devices/digital-sensors.md`)
