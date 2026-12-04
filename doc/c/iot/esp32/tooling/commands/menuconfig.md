**idf.py menuconfig**

> ferramenta de linha de comando, vem com o ESP-IDF

O `idf.py menuconfig` abre no terminal um menu com todas as opções de configuração do ESP-IDF e do projeto, organizado por componente, e grava as escolhas no `sdkconfig` ao sair

```bash
idf.py menuconfig
```

| Tecla | Ação |
|-------|------|
| setas | navegar |
| `Enter` | entrar em um submenu ou editar um valor |
| `Espaço` | marcar e desmarcar uma opção |
| `Esc` | voltar |
| `/` | procurar uma opção pelo nome |
| `?` | ajuda da opção selecionada |
| `S` | salvar |
| `Q` | sair |

- O `/` é a forma mais rápida de achar uma opção: `/` seguido de `STACK_SIZE` lista todas as opções com esse nome e onde ficam

---

**Menus mais usados**

| Menu | O que tem |
|------|-----------|
| `Serial flasher config` | tamanho da flash, velocidade de gravação |
| `Partition Table` | tabela padrão, com OTA ou própria |
| `Component config` e `ESP System Settings` | frequência da CPU, pilha da main task, watchdog, o que fazer em caso de panic |
| `Component config` e `FreeRTOS` | frequência do tick, rodar em um núcleo só |
| `Component config` e `Log` | nível padrão e cores do log |
| `Component config` e `Wi-Fi` | buffers e opções do rádio |

---

**Opções do próprio projeto**

Um arquivo `Kconfig.projbuild` dentro de `main/` cria um menu próprio no `menuconfig`, e cada opção vira uma macro `CONFIG_` no código:

```text
menu "Configuração do pisca"

    config PISCA_GPIO
        int "GPIO do LED"
        range 0 39
        default 2

    config PISCA_WIFI_SSID
        string "Nome da rede Wi-Fi"
        default "minha_rede"

endmenu
```

```c
#include "sdkconfig.h"

gpio_set_level(CONFIG_PISCA_GPIO, 1);
ESP_LOGI(TAG, "conectando em %s", CONFIG_PISCA_WIFI_SSID);
```

> Credenciais como a senha do Wi-Fi no `Kconfig.projbuild` acabam no `sdkconfig`. Se o `sdkconfig` for versionado no git, a senha vai junto
