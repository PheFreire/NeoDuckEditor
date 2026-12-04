**concepts**

> conceitos gerais do ESP32 e do ESP-IDF, valem para todos os componentes

As notas deste diretório explicam o que existe por baixo de qualquer firmware: o hardware do chip, quais pinos podem ser usados, o caminho do boot até o `app_main`, como a memória é dividida, como o projeto é organizado em componentes, como o `sdkconfig` configura tudo e os erros mais comuns de quem começa

---

**Conteúdo**

| Assunto | O que cobre | Ver |
|---------|-------------|-----|
| hardware | núcleos, clocks, memórias, periféricos | `hardware.md` |
| pinos | quais GPIO são livres, de entrada, de boot ou proibidos | `pinout.md` |
| boot | do reset até o `app_main`, e o que aparece no monitor | `boot.md` |
| `app_main` | a task principal, o que pode e o que não pode fazer | `app-main.md` |
| memória | IRAM, DRAM, flash, heap e pilha das tasks | `memory.md` |
| componentes | como o ESP-IDF e o projeto são divididos em bibliotecas | `components.md` |
| `sdkconfig` | as opções do projeto e as macros `CONFIG_` | `sdkconfig.md` |
| erros comuns | watchdog, stack overflow, brownout, pinos errados | `common-mistakes.md` |

- As ferramentas e o `idf.py` estão em `../tooling/`
