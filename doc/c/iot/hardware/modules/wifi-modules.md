**Módulos de Wi-Fi e antena**

> conceito de eletrônica, vale para qualquer placa

Os módulos de Wi-Fi externos, como o ESP-01 com o chip ESP8266, dão acesso à rede a microcontroladores que não têm rádio, recebendo comandos por UART, enquanto os módulos amplificadores e as antenas externas aumentam o alcance de um rádio que já existe, sem mudar nada no código

---

**ESP-01 e ESP8266**

| Item | Valor |
|------|-------|
| chip | ESP8266, Wi-Fi 2.4 GHz |
| alimentação | `3.3 V`, com picos de até `300 mA` |
| comunicação | UART, por comandos AT |
| pinos | 8, com só 2 GPIOs livres |

- O ESP-01 de fábrica vem com um firmware de comandos AT: o microcontrolador manda textos como `AT+CWJAP="rede","senha"` pela serial e o módulo conecta

- Ele também pode ser programado diretamente, como um microcontrolador independente

> O ESP32 já tem Wi-Fi embutido, mais rápido e mais completo que o ESP-01. Usar um ESP-01 junto com o ESP32 não acrescenta nada. Para usar a rede no ESP32, veja `doc/c/iot/esp32/wifi/wifi.md`

**Quando um módulo externo faz sentido:**

- Um projeto com um microcontrolador sem rádio, como o Arduino Uno, que precisa de rede

- Separar a parte de rede em um chip próprio, enquanto o microcontrolador principal fica com o controle de tempo real

---

**Antena**

O alcance do Wi-Fi depende mais da antena e dos obstáculos do que do chip:

| Placa | Antena |
|-------|--------|
| ESP32-WROOM-32 (DevKit comum) | antena impressa na placa, na ponta do módulo |
| ESP32-WROOM-32U | sem antena, com conector U.FL para antena externa |
| ESP32-WROVER-IE | sem antena, com conector U.FL |

- A antena impressa precisa ficar livre: nada de metal, fios ou a protoboard embaixo ou na frente dela, e o módulo na borda da placa

- Uma caixa de metal bloqueia quase todo o sinal. Use caixa plástica ou antena externa do lado de fora

- Um módulo com conector U.FL e uma antena externa de `2.4 GHz` com `3 dBi` a `5 dBi` dá o maior ganho de alcance com o menor custo

---

**Amplificador de Wi-Fi**

O módulo amplificador fica entre o rádio e a antena e aumenta a potência de transmissão e a sensibilidade de recepção:

- Ele precisa de um rádio com conector de antena externa, como o ESP32-WROOM-32U, ligado por cabo U.FL ou SMA

- Não há nada para programar. O amplificador é transparente para o software

- Um amplificador só funciona bem se melhorar os dois sentidos. Aumentar só a transmissão faz o ESP32 ser ouvido de longe, mas não ouvir a resposta

- A potência irradiada máxima em `2.4 GHz` tem limite definido pela legislação de cada país. Amplificadores potentes podem passar desse limite e interferir em outras redes

> Na maioria dos projetos, posicionar bem a placa, trocar para um módulo com antena externa e reduzir obstáculos resolve o alcance antes de precisar de amplificador

---

**Potência de transmissão do ESP32**

O próprio ESP32 permite ajustar a potência de transmissão por software, de cerca de `2 dBm` a `20 dBm`:

- Potência máxima dá o maior alcance e o maior consumo

- Baixar a potência reduz os picos de corrente e ajuda em placas com alimentação fraca que reiniciam ao transmitir

- O ajuste fica nas opções de Wi-Fi do `menuconfig` ou é feito em tempo de execução pelo driver de Wi-Fi
