**Componentes**

> conceito do build system do ESP-IDF

Um componente é uma biblioteca dentro do build system do ESP-IDF, um diretório com arquivos `.c`, headers e um `CMakeLists.txt` que declara o que ele compila, o que ele expõe e de quais outros componentes ele depende, e tanto o ESP-IDF quanto o seu projeto são formados só por componentes

> O build system junta todos os componentes usados em um único firmware. Cada componente vira uma biblioteca estática `.a`, e no final o linker junta tudo com o seu código (ver `doc/c/compilers/gcc/doc/libraries.md`)

---

**De onde vêm os componentes**

| Local | O que tem |
|-------|-----------|
| `$IDF_PATH/components/` | os componentes do ESP-IDF, como `driver`, `esp_wifi`, `nvs_flash`, `freertos` |
| `main/` | o componente principal do projeto, obrigatório |
| `components/` na raiz do projeto | componentes criados por você |
| `managed_components/` | componentes baixados pelo gerenciador de componentes |

```text
projeto/
├── CMakeLists.txt
├── main/
│   ├── CMakeLists.txt
│   └── main.c
└── components/
    └── sensor/
        ├── CMakeLists.txt
        ├── include/
        │   └── sensor.h      →  header público, visto por quem usa o componente
        └── sensor.c
```

---

**Componentes do ESP-IDF usados no curso**

| Componente | Header | O que oferece |
|------------|--------|---------------|
| `freertos` | `freertos/FreeRTOS.h`, `freertos/task.h` | tasks, filas, semáforos |
| `esp_driver_gpio` | `driver/gpio.h` | GPIO |
| `esp_driver_ledc` | `driver/ledc.h` | PWM |
| `esp_adc` | `esp_adc/adc_oneshot.h` | ADC |
| `esp_driver_uart` | `driver/uart.h` | UART |
| `esp_driver_i2c` | `driver/i2c_master.h` | I2C |
| `log` | `esp_log.h` | `ESP_LOGx` |
| `esp_timer` | `esp_timer.h` | timers de alta resolução |
| `nvs_flash` | `nvs_flash.h`, `nvs.h` | memória não volátil |
| `esp_event` | `esp_event.h` | loop de eventos |
| `esp_wifi` | `esp_wifi.h` | Wi-Fi |
| `esp_netif` | `esp_netif.h` | rede TCP/IP |
| `esp_http_client` | `esp_http_client.h` | cliente HTTP |

- Até a versão 5.2 os drivers ficavam todos no componente `driver`. Ele continua existindo e depende de todos os `esp_driver_...`, então `REQUIRES driver` funciona em todas as versões 5.x

- O componente `main` enxerga todos os componentes sem precisar listar nada. Só os componentes criados por você precisam do `REQUIRES` (ver `../tooling/build-system.md`)
