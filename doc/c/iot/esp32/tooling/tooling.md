**tooling**

> ferramentas de linha de comando, vêm com o ESP-IDF

O ESP-IDF é usado inteiro pela linha de comando: o `install.sh` e o `export.sh` preparam o terminal, o `idf.py` cria, configura, compila, grava e monitora o projeto, e por baixo dele trabalham o CMake, o Ninja, o compilador do ESP32 e o `esptool.py`

```bash
. ~/esp/esp-idf/export.sh                  # prepara o terminal
idf.py create-project pisca                # cria o projeto
cd pisca
idf.py set-target esp32                    # escolhe o chip
idf.py menuconfig                          # ajusta as opções (opcional)
idf.py -p /dev/cu.usbserial-0001 flash monitor   # compila, grava e mostra a saída
```

---

**Conteúdo**

| Assunto | O que cobre | Ver |
|---------|-------------|-----|
| instalação | pré-requisitos, clone, `install.sh`, `export.sh` | `installation.md` |
| estrutura do projeto | arquivos e pastas de um projeto | `project-structure.md` |
| build system | `CMakeLists.txt`, `idf_component_register`, `REQUIRES` | `build-system.md` |
| porta serial | encontrar a porta, drivers, modo de gravação | `serial-port.md` |
| partições | o que fica em cada parte da flash | `partitions.md` |

- Cada comando do `idf.py` tem sua nota em `commands/`

---

**O que o idf.py chama por baixo**

```text
idf.py build
  └── cmake   →  lê os CMakeLists.txt e o sdkconfig, gera o build/build.ninja
      └── ninja  →  chama o xtensa-esp32-elf-gcc para cada .c e o linker no final
                     →  build/projeto.elf  →  build/projeto.bin

idf.py flash
  └── esptool.py  →  grava bootloader.bin, partition-table.bin e projeto.bin pela serial

idf.py monitor
  └── esp-idf-monitor  →  lê a serial, colore os logs e decodifica backtraces
```

> O `idf.py` só existe no terminal em que o `export.sh` foi rodado. Em um terminal novo aparece `command not found: idf.py` até rodar o `export.sh` de novo
