**Erros comuns**

> conceito geral, problemas que aparecem em qualquer projeto com ESP-IDF

Quase todo problema de quem começa com o ESP32 aparece no monitor serial como um reinício com uma mensagem específica, e saber ler essa mensagem diz direto qual é a causa, seja um loop sem espera, uma pilha pequena, um `ESP_ERROR_CHECK` que falhou ou um pino de boot ligado errado

---

**Watchdog de task**

```text
E (5310) task_wdt: Task watchdog got triggered. The following tasks/users did not reset the watchdog in time:
E (5310) task_wdt:  - IDLE0 (CPU 0)
E (5310) task_wdt: Tasks currently running:
E (5310) task_wdt: CPU 0: minha_task
```

- Uma task ficou rodando sem pausa e a task de ociosidade (`IDLE0`) não conseguiu rodar por 5 segundos

- A causa quase sempre é um `while (1)` sem `vTaskDelay`, ou uma espera ativa como `while (!pronto) {}`

```c
// errado, ocupa a CPU sem parar
while (gpio_get_level(BOTAO) == 1) {
}

// certo, verifica a cada 10 ms e libera a CPU entre as verificações
while (gpio_get_level(BOTAO) == 1) {
    vTaskDelay(pdMS_TO_TICKS(10));
}
```

---

**Stack overflow**

```text
***ERROR*** A stack overflow in task minha_task has been detected.
```

- A pilha da task é menor do que ela precisa. Aumente o tamanho no `xTaskCreate` ou tire os arrays grandes das variáveis locais (ver `memory.md`)

- No `app_main`, aumente o `Main task stack size` no `menuconfig`

---

**ESP_ERROR_CHECK que falhou**

```text
ESP_ERROR_CHECK failed: esp_err_t 0x103 (ESP_ERR_INVALID_STATE) at 0x400d2a4c
file: "./main/main.c" line 42
func: app_main
expression: gpio_install_isr_service(0)
abort() was called at PC 0x40086a1f on core 0
```

- A mensagem já diz o erro, o arquivo, a linha e a chamada que falhou

- O `ESP_ERR_INVALID_STATE` quase sempre é algo iniciado duas vezes ou usado antes de ser iniciado (ver `../system/errors.md`)

---

**Guru Meditation Error**

```text
Guru Meditation Error: Core  0 panic'ed (LoadProhibited). Exception was unhandled.
...
Backtrace: 0x400d1234:0x3ffb5670 0x400d5678:0x3ffb5690
--- 0x400d1234: ler_sensor at /projeto/main/main.c:27
```

- `LoadProhibited` e `StoreProhibited` são leitura ou escrita por um ponteiro inválido, normalmente `NULL` ou não iniciado

- O `idf.py monitor` traduz o backtrace em função, arquivo e linha, mostrados nas linhas que começam com `---`

---

**Brownout**

```text
Brownout detector was triggered
```

- A tensão caiu abaixo do mínimo. Acontece quando o Wi-Fi liga e puxa mais corrente do que o cabo, a porta USB ou a fonte conseguem entregar

- Troque o cabo, use outra porta ou uma fonte externa. Desligar o detector esconde o problema e deixa o chip instável

---

**Outros problemas frequentes**

| Sintoma | Causa provável |
|---------|----------------|
| `Connecting........` e falha no `flash` | segure o `BOOT` durante a gravação, ou o monitor está aberto em outro terminal |
| a placa não aparece em `/dev` | cabo só de energia ou falta o driver CP210x ou CH340 |
| reinicia logo depois de gravar e não chega no `app_main` | algo ligado nos pinos de boot `0`, `2` ou `12` (ver `pinout.md`) |
| o chip trava ao usar um pino | pinos `6` a `11` são da flash |
| leitura do ADC falha com o Wi-Fi ligado | pino do ADC2, use o ADC1 |
| o log não aparece | nível de log da tag abaixo do usado, ou o `printf` sem `\n` ficou no buffer |
| `undefined reference` no link | o `.c` não está no `SRCS` do `CMakeLists.txt` |
