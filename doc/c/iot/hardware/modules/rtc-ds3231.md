**Módulo RTC DS3231**

> conceito de eletrônica, vale para qualquer placa

O módulo RTC (real time clock) é um relógio dedicado com bateria própria que continua contando segundos, minutos, horas e datas mesmo com o microcontrolador desligado, e o DS3231 guarda esses valores em registradores lidos e escritos por I2C, com uma precisão bem maior que a dos relógios RTC baratos por ter o cristal compensado por temperatura

> O microcontrolador também conta o tempo, mas zera ao reiniciar e perde a hora quando fica sem energia. O RTC é a fonte da hora certa ao ligar, quando não há rede para buscar a hora na internet

---

**DS3231 e DS1307**

| Item | DS3231 | DS1307 |
|------|--------|--------|
| precisão | cerca de 1 minuto por ano | vários minutos por mês |
| cristal | interno, compensado por temperatura | externo, sensível ao calor |
| alimentação | `2.3 V` a `5.5 V` | `4.5 V` a `5.5 V` |
| endereço I2C | `0x68` | `0x68` |
| extra | sensor de temperatura, dois alarmes | 56 bytes de RAM |

- O DS3231 funciona em `3.3 V` e é a escolha certa para um microcontrolador de `3.3 V`

- Os módulos DS3231 comuns (ZS-042) também trazem uma memória EEPROM AT24C32 no endereço `0x57`

---

**Ligação**

```text
VCC ── 3.3 V
GND ── GND
SDA ── pino SDA
SCL ── pino SCL
SQW ── não usado, ou pino de interrupção para os alarmes
```

- Alimentado em `3.3 V`, os pull-ups do módulo ficam em `3.3 V` e o barramento liga direto

- A bateria CR2032 mantém o relógio por anos com o módulo sem energia

> O módulo ZS-042 tem um circuito que tenta **carregar** a bateria, feito para a LIR2032 recarregável. Com uma CR2032 comum, que não é recarregável, ele pode estufar a bateria com o tempo. Use uma LIR2032, ou remova o resistor ou o diodo do circuito de carga, perto da bateria na placa

---

**Registradores**

| Endereço | Conteúdo | Faixa |
|----------|----------|-------|
| `0x00` | segundos | `00` a `59` |
| `0x01` | minutos | `00` a `59` |
| `0x02` | horas | `00` a `23` no modo de 24 horas |
| `0x03` | dia da semana | `1` a `7`, o significado é escolhido pelo programa |
| `0x04` | dia do mês | `01` a `31` |
| `0x05` | mês | `01` a `12`, o bit 7 é o século |
| `0x06` | ano | `00` a `99` |
| `0x0E` | controle | alarmes, saída SQW, oscilador |
| `0x0F` | status | o bit 7 (`OSF`) indica que o relógio parou em algum momento |
| `0x11` e `0x12` | temperatura | inteiro e fração em passos de 0.25 grau |

- Ler 7 bytes a partir do `0x00` traz a data e a hora inteiras em uma única transação

- O ponteiro de registrador avança sozinho a cada byte lido ou escrito

- O bit `OSF` ligado significa que a hora não é confiável, como na primeira vez que o módulo é ligado ou depois que a bateria acabou. O programa precisa acertar a hora e zerar esse bit

---

**BCD**

Os valores de data e hora são guardados em BCD (binary coded decimal): cada metade do byte guarda um dígito decimal, e não o número em binário:

```text
45 segundos

em binário comum:  45  = 0x2D = 0010 1101
em BCD:            4 5 = 0x45 = 0100 0101
```

```c
// BCD para número: dezena na metade de cima, unidade na de baixo
uint8_t bcd_para_num(uint8_t bcd)
{
    return (bcd >> 4) * 10 + (bcd & 0x0F);
}

// número para BCD
uint8_t num_para_bcd(uint8_t num)
{
    return ((num / 10) << 4) | (num % 10);
}

bcd_para_num(0x45);   // 45
num_para_bcd(45);     // 0x45
```

- Lido como hexadecimal, um valor BCD mostra o número decimal certo, o que facilita a depuração

- Alguns registradores misturam o valor com bits de controle. Nas horas, o bit 6 escolhe o modo de 12 ou 24 horas, e no mês o bit 7 é o século. Aplique uma máscara antes de converter

| Registrador | Máscara antes de converter |
|-------------|----------------------------|
| segundos | `0x7F` |
| minutos | `0x7F` |
| horas (24 horas) | `0x3F` |
| dia do mês | `0x3F` |
| mês | `0x1F` |

---

**Fuso horário**

O RTC não sabe nada sobre fuso horário ou horário de verão, ele só guarda os números escritos:

- Guarde no RTC a hora em UTC e deixe o programa converter para a hora local. Assim a mudança de fuso ou de horário de verão não exige mexer no relógio

- Quando o projeto tem Wi-Fi, a hora pode ser acertada pela internet e gravada no RTC, que passa a ser a referência quando a rede não está disponível

> A leitura dos registradores, a conversão de BCD e o acerto do relógio do sistema com o ESP32 estão em `doc/c/iot/esp32/devices/rtc-ds3231.md`
