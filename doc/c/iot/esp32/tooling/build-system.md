**Build system**

> CMake do ESP-IDF, configurado pelos `CMakeLists.txt` do projeto

O build system do ESP-IDF é uma camada sobre o CMake que organiza o projeto em componentes, descobre quais componentes cada um usa, aplica as opções do `sdkconfig`, compila cada componente como uma biblioteca estática e junta todas no firmware final, sem que o projeto precise escrever regras de compilação

> As funções comuns do CMake continuam valendo, mas o projeto não cria targets diretamente. Cada componente se registra com `idf_component_register`, e o ESP-IDF cria os targets a partir disso (ver `doc/c/compilers/cmake/cmake.md`)

---

**idf_component_register**

```cmake
idf_component_register(SRCS "sensor.c" "filtro.c"
                       INCLUDE_DIRS "include"
                       PRIV_INCLUDE_DIRS "src"
                       REQUIRES esp_driver_i2c
                       PRIV_REQUIRES nvs_flash esp_timer)
```

- `SRCS`: os arquivos `.c` compilados no componente

- `INCLUDE_DIRS`: pastas de headers públicos, vistas pelo próprio componente e por quem depende dele

- `PRIV_INCLUDE_DIRS`: pastas de headers só para uso interno

- `REQUIRES`: componentes usados nos headers públicos. Quem depende deste componente também passa a enxergar esses

- `PRIV_REQUIRES`: componentes usados só nos `.c`

---

**REQUIRES no componente main**

O `main` é tratado de forma especial: sem `REQUIRES`, ele enxerga todos os componentes do ESP-IDF e do projeto

```cmake
# funciona, main enxerga tudo
idf_component_register(SRCS "main.c" INCLUDE_DIRS ".")
```

- Componentes criados em `components/` **não** têm essa regra. Sem `REQUIRES` eles só enxergam um conjunto mínimo, e um `#include "driver/gpio.h"` falha com `No such file or directory`

```text
fatal error: driver/gpio.h: No such file or directory
```

```cmake
# components/led/CMakeLists.txt
idf_component_register(SRCS "led.c"
                       INCLUDE_DIRS "include"
                       PRIV_REQUIRES esp_driver_gpio)
```

---

**Criando um componente do projeto**

```text
components/led/
├── CMakeLists.txt
├── include/
│   └── led.h
└── led.c
```

```c
// components/led/include/led.h
#pragma once
#include "driver/gpio.h"

void led_iniciar(gpio_num_t pino);
void led_definir(gpio_num_t pino, int aceso);
```

```c
// main/main.c
#include "led.h"   // o build system já colocou components/led/include no caminho

void app_main(void)
{
    led_iniciar(GPIO_NUM_2);
    led_definir(GPIO_NUM_2, 1);
}
```

- O nome do componente é o nome da pasta, `led`

- Como o `led.h` inclui `driver/gpio.h`, o certo é `REQUIRES esp_driver_gpio` em vez de `PRIV_REQUIRES`, para quem incluir o `led.h` também enxergar o header do GPIO

> Componentes externos, publicados no registro de componentes da Espressif, são adicionados com `idf.py add-dependency` e baixados para `managed_components/` no próximo build (ver `commands/add-dependency.md`)
