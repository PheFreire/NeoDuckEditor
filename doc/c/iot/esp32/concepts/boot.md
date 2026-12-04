**Boot**

> conceito do ESP-IDF, do reset até o `app_main`

O boot é o caminho que o ESP32 percorre entre ligar e chegar no seu `app_main`, passando pelo bootloader gravado de fábrica no chip, pelo bootloader do ESP-IDF gravado na flash, pela tabela de partições e pela inicialização do firmware, cada etapa deixando mensagens no monitor serial

---

```text
reset
  │
  ▼
bootloader da ROM
  │  lê os pinos de boot. GPIO 0 em 0 → modo de gravação, espera o esptool
  │  GPIO 0 em 1 → carrega o próximo estágio da flash
  ▼
bootloader do ESP-IDF (flash 0x1000)
  │  lê a tabela de partições em 0x8000
  │  escolhe a partição de app (factory, ou a OTA ativa)
  ▼
firmware (flash 0x10000)
  │  inicia clocks, memória, heap, cache da flash
  │  inicia o FreeRTOS nos dois núcleos
  │  cria a main task
  ▼
app_main
```

---

**O que aparece no monitor**

```text
rst:0x1 (POWERON_RESET),boot:0x13 (SPI_FAST_FLASH_BOOT)   →  ROM: motivo do reset e modo de boot
I (31) boot: ESP-IDF v5.5 2nd stage bootloader             →  bootloader do ESP-IDF
I (45) boot: Partition Table:                              →  partições encontradas
I (52) boot:  0 nvs              WiFi data        01 02 00009000 00006000
I (59) boot:  1 phy_init         RF data          01 01 0000f000 00001000
I (66) boot:  2 factory          factory app      00 00 00010000 00100000
I (240) cpu_start: Pro cpu start user code                 →  firmware começou
I (290) main_task: Started on CPU0
I (300) main_task: Calling app_main()                      →  o seu código
```

- O `rst:` diz por que o chip reiniciou. `POWERON_RESET` é ligar a placa, `SW_CPU_RESET` é um `esp_restart` ou um erro, `TG1WDT_SYS_RESET` é o watchdog, `DEEPSLEEP_RESET` é acordar do deep sleep

- A primeira linha da ROM sai em 74880 baud, por isso aparece como lixo em alguns monitores. O `idf.py monitor` já trata isso

---

**Modo de gravação**

```text
rst:0x1 (POWERON_RESET),boot:0x3 (DOWNLOAD_BOOT(UART0/UART1/SDIO_REI_REO_V2))
waiting for download
```

- Esse é o estado em que o `idf.py flash` grava. A placa entra nele sozinha, porque o conversor USB serial controla os pinos `EN` e `GPIO 0`

- Se a placa ficar nesse estado ao ligar, algo está segurando o GPIO 0 em `0`

> Um erro no firmware que reinicia o chip em loop (boot loop) aparece como o mesmo log de boot se repetindo sem parar. A linha logo antes do `rst:` mostra o motivo, como `Guru Meditation Error` ou `abort() was called` (ver `common-mistakes.md`)
