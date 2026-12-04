**Pinos do ESP32**

> conceito do chip, vale para o ESP32 clássico

O ESP32 tem 34 GPIO numerados de `0` a `39`, mas nem todos podem ser usados livremente: alguns estão ligados na flash, alguns só funcionam como entrada e alguns decidem o modo de boot do chip, então escolher o pino errado faz o firmware não gravar, não iniciar ou travar ao acessar a flash

> Quase todo periférico pode usar quase qualquer pino. O ESP32 tem uma matriz interna (GPIO matrix) que liga o sinal de um periférico, como o TX de uma UART, a qualquer GPIO. Por isso os pinos são escolhidos na configuração, e não fixos no hardware. As exceções são o ADC, o DAC e o touch, que só existem em pinos específicos

---

**Classificação**

| Pinos | Situação | Uso |
|-------|----------|-----|
| `6` a `11` | ligados na flash interna do módulo | **nunca** use, o chip trava |
| `34`, `35`, `36`, `39` | só entrada, sem pull-up nem pull-down interno | botões com resistor externo, ADC |
| `0` | boot, precisa estar em `1` no reset para rodar o firmware | botão BOOT, evite como saída |
| `2` | boot, precisa estar em `0` ou solto para gravar | LED da placa em muitas DevKits |
| `5`, `15` | boot, mudam mensagens e tempo do boot | livres com cuidado |
| `12` | boot, define a tensão da flash, precisa estar em `0` no reset | evite, pode impedir o boot |
| `1`, `3` | TX e RX da UART0, usados pelo USB | evite, são o monitor e a gravação |
| `4`, `13`, `14`, `16` a `19`, `21` a `23`, `25` a `27`, `32`, `33` | livres | uso geral |

- Os pinos de boot (strapping pins) são lidos uma única vez, no instante do reset. Depois disso viram GPIO comuns, mas um circuito ligado neles pode mudar o valor lido no reset e impedir o chip de iniciar

- Os números `20`, `24`, `28`, `29`, `30` e `31` não existem no ESP32 clássico

---

**Pinos com função fixa**

| Função | Pinos |
|--------|-------|
| ADC1 | `32` a `39` |
| ADC2 | `0`, `2`, `4`, `12` a `15`, `25` a `27` |
| DAC | `25`, `26` |
| touch | `0`, `2`, `4`, `12` a `15`, `27`, `32`, `33` |
| I2C padrão nos exemplos | SDA `21`, SCL `22` |
| UART2 padrão nos exemplos | TX `17`, RX `16` |

> O ADC2 é usado pelo rádio. Com o Wi-Fi ligado, as leituras do ADC2 falham, então prefira sempre os pinos do ADC1 (ver `../adc/adc.md`)

---

**Escolhendo pinos para um projeto**

- Comece pelos livres da tabela. Eles não têm nenhuma condição no boot

- Use `34` a `39` para entradas, deixando os outros livres para saídas

- Use os pinos de boot só para coisas que não forçam nível no reset, como um LED com resistor

- Confira o desenho da sua placa. Algumas DevKits não expõem todos os pinos, e placas com câmera ou display já usam vários deles
