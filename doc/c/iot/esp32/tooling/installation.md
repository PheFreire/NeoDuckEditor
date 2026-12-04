**Instalação**

> ferramenta de linha de comando, instalada a partir do repositório do ESP-IDF

A instalação do ESP-IDF é feita em três partes: instalar os pré-requisitos do sistema, clonar o repositório com o código do framework e rodar o `install.sh`, que baixa o compilador e as ferramentas para `~/.espressif`, deixando o `export.sh` para ativar tudo em cada terminal

---

**Pré-requisitos**

```bash
# macOS
xcode-select --install                     # git e ferramentas de compilação
brew install cmake ninja dfu-util python3

# Linux (Debian e Ubuntu)
sudo apt install git wget flex bison gperf python3 python3-pip python3-venv \
    cmake ninja-build ccache libffi-dev libssl-dev dfu-util libusb-1.0-0
```

- Em Macs com chip Apple, o `install.sh` pode pedir o Rosetta 2 para algumas ferramentas: `softwareupdate --install-rosetta --agree-to-license`

---

**Clonando o ESP-IDF**

```bash
mkdir -p ~/esp
cd ~/esp
git clone -b v5.5 --recursive https://github.com/espressif/esp-idf.git
```

- O `-b v5.5` escolhe a versão. Use a versão estável mais recente das releases do repositório, e a mesma em todos os projetos de uma equipe

- O `--recursive` baixa também os submódulos, como o código do Wi-Fi e do Bluetooth. Sem ele o build falha com arquivos faltando. Para consertar um clone sem ele: `git submodule update --init --recursive`

---

**Instalando as ferramentas**

```bash
cd ~/esp/esp-idf
./install.sh esp32              # só o compilador do ESP32
./install.sh esp32,esp32s3      # mais de um chip
./install.sh all                # todos os chips
```

- Baixa o compilador, o OpenOCD, o `esptool.py` e cria um ambiente Python isolado em `~/.espressif`

- Precisa rodar de novo depois de trocar a versão do ESP-IDF com `git checkout`

---

**Ativando no terminal**

```bash
. ~/esp/esp-idf/export.sh
```

```text
Done! You can now compile ESP-IDF projects.
Go to the project directory and run:
  idf.py build
```

- O ponto no início (`.`) roda o script no terminal atual, em vez de em um terminal filho. Sem ele, o `PATH` alterado se perde quando o script termina

- Define o `IDF_PATH` e coloca o `idf.py` e o compilador no `PATH`, só para esse terminal

- Um alias evita digitar o caminho:

```bash
# no ~/.zshrc
alias get_idf='. $HOME/esp/esp-idf/export.sh'
```

> Não coloque o `export.sh` direto no `~/.zshrc`. Ele demora alguns segundos e muda o Python do terminal, o que atrapalha terminais que não são usados para o ESP32

---

**Conferindo**

```bash
idf.py --version        # ESP-IDF v5.5
xtensa-esp32-elf-gcc --version
echo $IDF_PATH          # /Users/voce/esp/esp-idf
```

---

**Atualizando**

```bash
cd ~/esp/esp-idf
git fetch
git checkout v5.5.1
git submodule update --init --recursive
./install.sh esp32
```

- Depois de atualizar, rode `idf.py fullclean` nos projetos antes do próximo build (ver `commands/fullclean.md`)
