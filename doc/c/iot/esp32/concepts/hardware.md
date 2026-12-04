**Hardware do ESP32**

> conceito do chip, vale para todo o ESP-IDF

O ESP32 é um SoC (system on chip), um único chip que junta os processadores, a memória RAM, o rádio de Wi-Fi e Bluetooth e todos os periféricos, como GPIO, ADC, UART e I2C, precisando só de uma memória flash externa e de alguns componentes de apoio para funcionar

> Um periférico é um circuito dentro do chip dedicado a uma tarefa, como gerar PWM ou transmitir bytes pela UART. Depois de configurado ele trabalha sozinho, sem ocupar a CPU, e o driver do ESP-IDF é o código que escreve nos registradores desse circuito por você

```text
ESP32
├── CPU 0 (PRO_CPU)   →  Xtensa LX6, até 240 MHz, roda o app_main e o Wi-Fi
├── CPU 1 (APP_CPU)   →  Xtensa LX6, até 240 MHz, livre para as tasks do programa
├── ROM               →  bootloader de fábrica e funções básicas
├── SRAM (520 KB)     →  dividida em IRAM (código rápido) e DRAM (dados)
├── RTC               →  memória e timer que continuam ligados no deep sleep
├── rádio             →  Wi-Fi 2.4 GHz e Bluetooth
└── periféricos       →  GPIO, ADC, DAC, LEDC, UART, I2C, SPI, timers, touch
         │
flash externa (4 MB)  →  bootloader, partições, firmware e NVS
```

---

**Placa de desenvolvimento**

O chip sozinho não se liga no computador. A placa de desenvolvimento, como a ESP32 DevKit, junta o módulo do ESP32 com o que falta para programar pelo USB:

- **módulo** (como o ESP32-WROOM-32): o chip, a flash, o cristal e a antena embaixo de uma tampa de metal

- **conversor USB serial** (CP2102 ou CH340): transforma o USB do computador na UART0 do chip, por onde o firmware é gravado e o monitor lê a saída

- **regulador de tensão**: transforma os 5 V do USB nos 3.3 V que o chip usa

- **botão EN**: reseta o chip

- **botão BOOT**: ligado ao GPIO 0. Segurado durante o reset, coloca o chip no modo de gravação

- **LED**: em muitas placas fica ligado ao GPIO 2, mas não em todas

> Os pinos do ESP32 trabalham com 3.3 V. Ligar um sinal de 5 V em um GPIO pode queimar o chip. Para conversar com um módulo de 5 V, use um divisor resistivo ou um conversor de nível lógico (ver `doc/c/iot/hardware/basics/level-shifting.md`)

---

**Clock e consumo**

| Modo | Consumo típico | O que fica ligado |
|------|----------------|-------------------|
| ativo com Wi-Fi transmitindo | de 160 a 260 mA | tudo |
| ativo sem rádio | de 30 a 70 mA | CPUs e periféricos |
| light sleep | cerca de 0.8 mA | memória mantida, CPUs pausadas |
| deep sleep | cerca de 10 uA | só o RTC e a memória RTC |

- A frequência da CPU é escolhida no `menuconfig`, em `Component config` e `ESP System Settings`, com `160 MHz` como padrão

- O deep sleep é a forma de rodar com bateria: o chip dorme, acorda por um timer ou por um pino, roda o `app_main` do início e dorme de novo (ver `../system/sleep.md`)

---

**Periféricos usados neste curso**

| Periférico | Para que serve | Ver |
|------------|----------------|-----|
| GPIO | ligar e desligar pinos, ler botões | `../gpio/gpio.md` |
| LEDC | PWM para brilho de LED, motores e servos | `../ledc/ledc.md` |
| ADC | ler tensões analógicas, como potenciômetros e sensores | `../adc/adc.md` |
| UART | serial com GPS, módulos e outros microcontroladores | `../uart/uart.md` |
| I2C | sensores e displays em dois fios | `../i2c/i2c.md` |
| Wi-Fi | conectar na rede e na internet | `../wifi/wifi.md` |
