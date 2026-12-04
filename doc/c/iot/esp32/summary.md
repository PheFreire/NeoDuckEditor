# ESP32 com ESP-IDF

---

## O que é o ESP32

O ESP32 é um microcontrolador de 32 bits com Wi-Fi e Bluetooth já integrados.

Um microcontrolador é um pequeno computador completo dentro de um único chip. Ele reúne processador, memória e entradas/saídas para executar um programa específico de forma contínua e pinos GPIO que permite com que ele se integre com componentes e circuitos eletrônicos (módulos) os controlando e lendo seus dados.

O único tipo de dado que um microcontrolador é capaz de receber e enviar dos módulos eletrônicos pelos pinos GPIO é energia elétrica (sinal elétrico); Em outras palavras a comunicação entre o microcontrolador e os módulos eletrônicos ocorre exclusivamente por meio de variações da corrente elétrica (em miliamperes) ou da tensão (em volts) nos fios para representar informações.

Na prática, essa variação de corrente funciona como um "código" que outro módulo, central ou o próprio microcontrolador conseguem ler e transformar em informações capazes de serem lidas, interpretadas e controladas por código pelo microcontrolador ou virar ações mecânicas nos módulos.

---

## Portas do ESP32

As portas (pinos GPIO) do ESP32 são divididas em pinos de alimentação, pinos de controle e pinos de dados, sendo que cada GPIO pode assumir funções específicas como ler sinais analógicos, gerar pulsos ou comunicar-se com outros chips.

Embora a placa tenha cerca de 30 a 38 pinos físicos, nem todos fazem a mesma coisa. Eles se dividem nestes grupos principais:

**Pinos de Energia e Controle (Não programáveis)**

- GND (Terra): É o polo negativo (0V). Todo componente ligado ao ESP32 precisa ter seu GND conectado ao GND da placa.

- 3V3 e VIN (ou 5V): Fornecem energia para alimentar os módulos. O 3V3 entrega 3,3 volts regulados; o VIN entrega cerca de 5 volts (quando a placa está ligada no USB).

- EN (Enable): Botão/pino de reinicialização (Reset) que reinicia o chip quando ligado ao GND.

**Pinos GPIO (Entrada e Saída de Uso Geral)**

São os pinos programáveis onde você liga sensores e motores. Eles podem trabalhar de formas diferentes:

- Digital (Entrada e Saída): Entende apenas dois estados: ligado (3,3V = 1 no código) ou desligado (0V = 0 no código). Serve para ler se um botão foi apertado ou para acender e apagar um LED.

- Analógica de Entrada (ADC): Lê variações contínuas de voltagem entre 0V e 3,3V e transforma esse sinal em números de 0 a 4095 no código. É usada para ler sensores de luz (LDR), temperatura ou potenciômetros.

- Saída PWM: Simula uma variação de potência ligando e desligando o pino muito rápido. Serve para controlar o ângulo de um servo motor ou ajustar o brilho de um LED.

- Saída Analógica Real (DAC): Gera uma voltagem contínua intermediária (como 1,5V ou 2,2V) em vez de ficar apenas entre 0V e 3,3V. Está disponível apenas nos pinos GPIO 25 e 26 e serve para gerar sons simples ou sinais de áudio.

- Comunicação (I2C, SPI e UART): São pinos usados para "conversar" e trocar pacotes de dados complexos com módulos mais avançados, como telas OLED, leitores de cartão SD ou módulos GPS.

- Sensor de Toque (Touch): Detecta a carga elétrica do dedo humano sem precisar de nenhum botão físico, permitindo criar botões sensíveis ao toque ligando apenas um fio ao pino.

**Pinos com Restrições Importantes**

- Apenas Entrada (GPIO 34, 35, 36 e 39): Esses pinos só leem dados de sensores. Eles não conseguem enviar energia para acender um LED ou girar um motor.

- Pinos de Inicialização / Strapping (GPIO 0, 2, 12, 15): O ESP32 lê o estado elétrico desses pinos no milissegundo em que é ligado para saber se deve rodar o código ou entrar em modo de gravação. (Evite ligar módulos pesados neles).

- Conflito com Wi-Fi (ADC2): Os pinos analógicos do grupo ADC2 (como GPIO 2, 4, 12 a 15, 25 a 27) param de ler sensores analógicos enquanto o Wi-Fi está ligado. Para sensores analógicos com Wi-Fi ativo, dê sempre preferência aos pinos do grupo ADC1 (GPIO 32 a 39).

---

## ESP-IDF

Um microcontrolador não roda um sistema operacional como Linux ou macOS. O programa que você escreve vira um único binário chamado firmware, que é gravado na memória flash da placa e começa a rodar sozinho toda vez que ela é ligada. Não existe terminal, sistema de arquivos ou processos, só o seu firmware.

O ESP-IDF é o framework em C que a fabricante do chip mantém para programá-lo, trazendo o compilador, o sistema de build, o sistema operacional de tempo real (FreeRTOS), os drivers de cada periférico e a ferramenta de linha de comando `idf.py`, que compila, grava e mostra a saída do programa rodando na placa.

O ESP-IDF não é uma biblioteca que se instala com um gerenciador de pacotes e se inclui com `-l`. Ele é um diretório com o código fonte de tudo, e cada projeto compila junto o pedaço que usa. Por isso o primeiro build demora alguns minutos e os seguintes só recompilam o que mudou

- O ESP-IDF é o mesmo para todas as variantes. O chip é escolhido com `idf.py set-target`, e a maior parte do código funciona em todos os chips sem mudanças.

- Os detalhes do hardware, dos pinos e das memórias estão em `concepts/hardware.md` e `concepts/pinout.md`.

**O que compõe o ESP-IDF**

- toolchain: O gcc compilado para o processador do ESP32 (`xtensa-esp32-elf-gcc`)

- build system: CMake e Ninja, organizados em componentes.

- idf.py: A CLI que configura, compila, grava e monitora o projeto.

- esptool.py: Grava o binário na flash pela porta serial, chamado pelo `idf.py flash`.

- FreeRTOS: O sistema operacional de tempo real que divide a CPU entre as tasks.

- componentes: Bibliotecas de drivers e serviços, cada uma com seus headers.

- Kconfig e sdkconfig: As opções de configuração do projeto, editadas no `idf.py menuconfig`.

---

## Instalação

O ESP-IDF é instalado clonando o repositório oficial da Espressif e rodando o script de instalação, que baixa o compilador (`xtensa-esp32-elf-gcc`), o Python virtual environment e as ferramentas necessárias para dentro de `~/.espressif`.


**Pré-requisitos no macOS e no Linux**

```bash
# macOS
xcode-select --install
brew install cmake ninja dfu-util python3

# Linux (Debian e Ubuntu)
sudo apt install git wget flex bison gperf python3 python3-pip python3-venv \
    cmake ninja-build ccache libffi-dev libssl-dev dfu-util libusb-1.0-0
```


**Clonando e instalando**

```bash
mkdir -p ~/esp
cd ~/esp
git clone -b v5.5 --recursive https://github.com/espressif/esp-idf.git

cd ~/esp/esp-idf
# baixa o compilador e as ferramentas apenas para o ESP32
./install.sh esp32
```


**Ativando em cada terminal novo**

```bash
# coloca o idf.py e o compilador no PATH deste terminal
. ~/esp/esp-idf/export.sh

# verifica a instalação (ex: ESP-IDF v5.5)
idf.py --version

```


- Execução única: O `install.sh` só precisa rodar uma vez, ou novamente caso você atualize/troque a versão do ESP-IDF.

- Atalho no terminal: O `export.sh` vale apenas para a sessão do terminal atual. Criar um alias no `~/.zshrc` ou `~/.bashrc` evita digitar o caminho toda vez: `alias get_idf='. ~/esp/esp-idf/export.sh'`.

- Versão do framework: Troque o `v5.5` no comando `git clone` pela tag da versão estável mais recente listada nas *Releases* do repositório.

- Permissão USB no Linux: Se o acesso à porta serial (`/dev/ttyUSB0`) for negado na hora de gravar a placa, adicione seu usuário ao grupo de comunicação serial com `sudo usermod -a -G dialout $USER` e reinicie a sessão.

- Referência detalhada: O passo a passo completo, incluindo solução de problemas comuns e suporte ao Windows, está em `tooling/installation.md`.

---

## Abstrações

O ESP-IDF repete os mesmos padrões de arquitetura em todos os seus periféricos e serviços. Em vez de aprender uma lógica nova para cada sensor, protocolo ou módulo sem fio, você sempre vai lidar com estas sete peças fundamentais:

---

**Componente**

No ESP-IDF, tudo é modularizado em componentes. Um componente é uma unidade isolada de código (equivalente a uma biblioteca) que contém os arquivos de implementação (`.c`), os cabeçalhos públicos (`include/*.h`) e um arquivo `CMakeLists.txt` que declara suas dependências (`REQUIRES`).

Durante o build, o CMake varre apenas os componentes que o seu código realmente importa, compilando cada um como uma biblioteca estática e linkando tudo no binário final do firmware.

- Tipos: Componentes nativos do framework (como `driver`, `esp_wifi`, `nvs_flash`) ou componentes próprios que você cria dentro da pasta `components/` do projeto. O próprio diretório `main/` do seu projeto é tratado pelo sistema de build como um componente especial.

---

**Task**

Como um microcontrolador não possui um sistema operacional tradicional com múltiplos processos isolados como no Linux, a execução simultânea de tarefas no ESP-IDF é feita através de tasks gerenciadas pelo `FreeRTOS` (o sistema operacional de tempo real embutido no framework).


Na prática, uma task é uma função comum em C que funciona como um "mini-programa" independente dentro do mesmo firmware, possuindo:

- Seu próprio loop infinito (while (1)): Como uma task não tem um programa pai para onde retornar, ela nunca deve simplesmente chegar ao final da função (fazer isso sem chamar vTaskDelete(NULL) causa erro fatal no FreeRTOS e reinicia o chip). Ela deve rodar continuamente ou se encerrar explicitamente ao concluir seu trabalho.

- Pilha de memória dedicada (`Stack`): Ao criar a task, você reserva uma quantidade exata de bytes na RAM (ex: `2048` ou `4096` bytes) exclusiva para guardar as variáveis locais e chamadas de função daquela task, sem invadir a memória das outras.

- Nível de prioridade: Um número inteiro (quanto maior, mais urgente) que diz ao escalonador (`scheduler`) quem deve assumir o processador primeiro quando duas tasks querem rodar ao mesmo tempo.

- O escalonador alterna a execução entre as tasks a cada milissegundo (e as distribui entre os dois núcleos do ESP32: `Core 0` e `Core 1`), garantindo que o Wi-Fi funcione em segundo plano sem travar a leitura dos sensores ou o piscar de um LED.


Regras de ouro no uso de Tasks:

- Ceder a CPU (`vTaskDelay`): Dentro do loop infinito de uma task, é obrigatório usar `vTaskDelay()` para pausá-la por alguns milissegundos. Isso libera o processador para outras tasks rodarem e evita que o sistema trave e dispare o `Watchdog Timer` (alarme de travamento do chip).

- Núcleos do ESP32: O `Core 0` costuma cuidar das tarefas pesadas de rede (Wi-Fi e Bluetooth), enquanto o `Core 1` fica mais livre para a lógica da sua aplicação.


Funções de criação:

- `xTaskCreate()`: Cria a task e deixa o FreeRTOS escolher automaticamente em qual dos dois núcleos ela vai rodar.

- `xTaskCreatePinnedToCore()`: Cria a task e a "prende" para rodar exclusivamente no núcleo escolhido (`0` ou `1`).


Exemplo:

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "esp_log.h"

// Task 1: Fica lendo um sensor a cada 500 milissegundos
void task_sensor(void *pvParameters) 
{
    while (1) {
        ESP_LOGI("SENSOR", "Lendo temperatura...");

        // Pausa a task por 500 ms e libera o processador para outras tasks
        vTaskDelay(pdMS_TO_TICKS(500));
    }
}

// Task 2: Envia dados pela rede a cada 2 segundos
void task_rede(void *pvParameters) 
{
    while (1) {
        ESP_LOGI("REDE", "Enviando dados via Wi-Fi...");

        // Pausa a task por 2000 ms (2 segundos)
        vTaskDelay(pdMS_TO_TICKS(2000));
    }
}

// A própria app_main() já nasce como a primeira task do sistema
void app_main(void) 
{
    // Cria a task do sensor (2048 bytes de stack, prioridade 5) em qualquer núcleo
    xTaskCreate(task_sensor, "TaskSensor", 2048, NULL, 5, NULL);

    // Cria a task de rede (4096 bytes de stack, prioridade 4) fixada no Core 1
    xTaskCreatePinnedToCore(task_rede, "TaskRede", 4096, NULL, 4, NULL, 1);
}

```

---

**Handle**

Um handle é um ponteiro opaco (uma referência de memória cujo conteúdo interno fica escondido do programador) que identifica uma instância ativa de um recurso, periférico ou task criada pelo ESP-IDF, funcionando sob a mesma lógica de um `file descriptor` (`fd`) no Linux.

Como você pode ter duas portas UART, três timers ou várias tasks rodando ao mesmo tempo, o handle funciona como um "crachá": você o recebe ao inicializar o recurso e o passa como argumento nas funções seguintes para que o driver saiba exatamente qual instância deve controlar ou destruir.

- Types comuns:
  - `TaskHandle_t`: Identifica uma task criada no FreeRTOS. Você guarda esse handle quando precisa passar para funções de controle como `vTaskSuspend()` (pausar), `vTaskResume()` (retomar) ou `vTaskDelete()` (encerrar) aquela task específica a partir de outro ponto do código.

  - `nvs_handle_t`: Identifica um `namespace` (seção) aberto dentro da memória flash não volátil (NVS). Você passa esse handle para funções como `nvs_set_*()` e `nvs_get_*()` para salvar ou ler dados permanentes (como senhas de Wi-Fi ou configurações) que não somem quando o ESP32 reinicia.

  - `adc_oneshot_unit_handle_t`: Identifica um dos blocos físicos do conversor analógico-digital (`ADC_UNIT_1` ou `ADC_UNIT_2`) já inicializado na memória. Você passa esse handle para funções como `adc_oneshot_config_channel()` (configurar canais) e `adc_oneshot_read()` (ler a voltagem dos sensores).

Exemplo:

```c
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"

// Função da task que será controlada pelo handle
void minha_task(void *pvParameters) 
{
    while (1) {
        vTaskDelay(pdMS_TO_TICKS(1000));
    }
}

void exemplo_task_handle(void) 
{
    // Declara o handle (o "crachá") que vai identificar a task
    TaskHandle_t handle_task = NULL;

    // Cria a task e preenche o handle passando o endereço dele (&)
    xTaskCreate(minha_task, "MinhaTask", 2048, NULL, 5, &handle_task);

    // Usa o handle para pausar e depois retomar exatamente aquela task
    vTaskSuspend(handle_task);
    vTaskResume(handle_task);
}

```

---

**Struct de configuração**

No ESP-IDF, a inicialização de periféricos e serviços é padronizada através de `structs de configuração` (`*_config_t`), evitando assinaturas de funções com longas listas de argumentos posicionais.

Ela funciona como um descritor em C: você instancia a estrutura, define os parâmetros desejados por meio de `designated initializers` (`.campo = valor`) e passa seu endereço de memória (`&config`) para uma função de configuração aplicá-los ao hardware.

Vantagens desse padrão na arquitetura do framework:

- Zero-initialization automático: Ao inicializar uma struct em C com `{ .campo = valor }`, qualquer campo omitido é automaticamente zerado pelo compilador, evitando comportamento indefinido por lixo de memória.

- Legibilidade explícita: Parâmetros nomeados como `.baud_rate = 115200` tornam o código autoexplicativo sem exigir consulta constante à assinatura da função.

- Retrocompatibilidade (ABI/API): Permite que a Espressif adicione novos campos opcionais às estruturas em versões futuras do SDK sem quebrar a compilação de códigos existentes.

Types comuns:

- `gpio_config_t`: Configura um ou mais pinos digitais simultaneamente, definindo:
    - A máscara de pinos (pin_bit_mask): Um inteiro de 64 bits (ULL) onde cada bit funciona como uma chave para uma porta física do ESP32 (1 = aplica a configuração, 0 = ignora). Em vez de escrever o número binário inteiro, usamos 1ULL << N para deslocar o bit 1 até a posição do pino N e o operador | para combinar várias portas (ex: (1ULL << GPIO_NUM_2) | (1ULL << GPIO_NUM_4) gera o binário ...00010100, selecionando os pinos 2 e 4 simultaneamente).

    - A direção (`mode`): Define se o pino vai atuar como entrada de dados (`INPUT`), saída de sinal (`OUTPUT`) ou ambos.

    - Os resistores internos (pull_up_en / pull_down_en): Impedem que um pino de entrada fique "flutuando" (captando ruído eletromagnético como uma antena e gerando leituras falsas de 0 e 1 quando um botão está solto). O pull_up_en conecta o pino internamente ao 3,3V mantendo-o travado em 1 até ser ligado ao GND; já o pull_down_en conecta ao GND mantendo-o travado em 0 até receber 3,3V.

    - O tipo de interrupção (`intr_type`): Configura se o hardware deve disparar um alerta imediato no processador quando o sinal subir, descer ou mudar de estado.

    - Essa struct é aplicada por `gpio_config()`.

Exemplo:

```c
#include "driver/gpio.h"

// Configurar as portas GPIO 2 e GPIO 4 simultaneamente como entradas com pull-up
void configurar_gpio(void) 
{
    // Preenche a struct com os parâmetros dos pinos digitais
    gpio_config_t config_gpio = {

        // Seleciona os pinos 2 e 4 de uma só vez usando deslocamento de bits
        .pin_bit_mask = (1ULL << GPIO_NUM_2) | (1ULL << GPIO_NUM_4),

        // Define os pinos selecionados como entrada de dados
        .mode = GPIO_MODE_INPUT,

        // Ativa o resistor interno de pull-up (trava em 3,3V até ser ligado ao GND)
        .pull_up_en = GPIO_PULLUP_ENABLE,

        // Mantém o resistor interno de pull-down desativado
        .pull_down_en = GPIO_PULLDOWN_DISABLE,

        // Dispara uma interrupção quando o sinal cair de 1 para 0 (botão apertado)
        .intr_type = GPIO_INTR_NEGEDGE
    };

    // Aplica a configuração no hardware passando o endereço (&) da struct
    gpio_config(&config_gpio);
}
```

---

- `uart_config_t`: Configura os parâmetros da comunicação serial assíncrona (**UART** — o protocolo usado para trocar dados byte a byte entre o ESP32 e o computador via USB, módulos GPS, leitores RFID ou outros microcontroladores através de dois fios de dados, `TX` e `RX`), definindo:

    - A taxa de transmissão (`baud_rate`): Define a velocidade de envio e recebimento dos bits por segundo (ex: `115200` bps), que precisa ser idêntica nos dois dispositivos conectados.

    - A largura dos dados (`data_bits`): Quantos bits compõem cada pacote de caractere transmitido (geralmente `UART_DATA_8_BITS`).

    - A paridade (parity): Adiciona um bit extra de verificação ao final do pacote para detectar se algum bit foi invertido por ruído elétrico no fio. Funciona contando a quantidade de bits 1 enviados e ajustando o bit extra para manter o total sempre par (UART_PARITY_EVEN) ou sempre ímpar (UART_PARITY_ODD), ou pode ser desativada (UART_PARITY_DISABLE, padrão mais comum).

    - Os stop bits (`stop_bits`): Funciona como o "espaço em branco" entre pacotes; define uma pequena pausa (de 1 ou 2 bits, usando `UART_STOP_BITS_1` ou `UART_STOP_BITS_2`) ao final de cada pacote enviado para que o receptor saiba onde um dado termina e o próximo começa, sem misturar tudo.

    - Essa struct é aplicada por `uart_param_config()`.

Exemplo:

```c
#include "driver/uart.h"

// Configurar a comunicação serial UART0 a 115200 bps
void configurar_uart(void) 
{
    // Preenche a struct com os parâmetros da comunicação serial
    uart_config_t config_uart = {

        // Define a velocidade de transmissão em bits por segundo
        .baud_rate = 115200,

        // Define o tamanho de cada pacote de dados (8 bits = 1 byte)
        .data_bits = UART_DATA_8_BITS,

        // Desativa o bit extra de verificação de erro (padrão mais comum)
        .parity = UART_PARITY_DISABLE,

        // Define 1 bit de pausa ("espaço em branco") ao final de cada pacote
        .stop_bits = UART_STOP_BITS_1,

        // Desativa o controle de fluxo por hardware (fios extras RTS/CTS)
        .flow_ctrl = UART_HW_FLOWCTRL_DISABLE
    };

    // Aplica a configuração na porta UART_NUM_0 passando o endereço (&) da struct
    uart_param_config(UART_NUM_0, &config_uart);
}
```

---

- `ledc_channel_config_t`: Configura um canal do periférico `LEDC` (o controlador de PWM do ESP32, usado para gerar pulsos rápidos que controlam o brilho de LEDs, a velocidade de motores ou o ângulo de servo motores), conectando o relógio gerador de pulsos até a porta física da placa ao definir:

    - A porta física (`gpio_num`): Especifica o pino físico do ESP32 por onde o sinal PWM vai sair (ex: `GPIO_NUM_13`).

    - O canal interno de PWM (`channel`): Escolhe qual das 8 "faixas de controle" independentes do chip (LEDC_CHANNEL_0 a 7) vai gerenciar esse sinal. Permite controlar vários dispositivos ao mesmo tempo (ex: um servo no canal 0 e um LED no canal 1) sem interferência, e passa a ser o identificador usado pelo código para alterar a potência daquele pino.

    - O timer de referência (`timer_sel`): Conecta o canal a um dos 4 contadores internos de tempo do chip (LEDC_TIMER_0 a 3), que funcionam como um "metrônomo" ditando quantas vezes por segundo o pulso acontece (a frequência, como 50 Hz para servos ou 5 kHz para LEDs). Vários canais podem compartilhar o mesmo timer se operarem na mesma frequência.

    - O duty cycle inicial (duty): Enquanto o `timer_sel` dita o ritmo das batidas (a frequência), o `duty` define a força ou largura de cada batida, ou seja, quanto tempo o pino `gpio_num` fica ligado em 3,3V dentro de cada ciclo logo que o `channel` é ativado. Na prática, é o valor de partida do dispositivo (como o brilho inicial de um LED ou o ângulo inicial de um servo), escrito como um número dentro da escala do timer (ex: em uma escala de 0 a 1023, 0 começa desligado, 512 começa na metade e 1023 no máximo).

    - Essa struct é aplicada por `ledc_channel_config()`.

Exemplo:

```c
#include "driver/ledc.h"

// Iniciar um LED na GPIO 13 com 50% de brilho
void configurar_pwm(void) 
{
    // Preenche a struct com os parâmetros do canal PWM
    ledc_channel_config_t config_canal = {

        // Porta física onde o sinal vai sair
        .gpio_num = GPIO_NUM_13,

        // Modo de operação do periférico
        .speed_mode = LEDC_LOW_SPEED_MODE,

        // Escolhe a faixa de controle 0
        .channel = LEDC_CHANNEL_0,

        // Conecta ao metrônomo (timer) 0
        .timer_sel = LEDC_TIMER_0,

        // Inicia em 50% de potência (escala 0-1023)
        .duty = 512,

        // Ponto de início do pulso no ciclo
        .hpoint = 0
    };

    // Aplica a configuração no hardware passando o endereço (&) da struct
    ledc_channel_config(&config_canal);
}
```

---

**Código de retorno (`esp_err_t`)**

Quase todas as funções do ESP-IDF seguem o padrão de retornar um inteiro tipado como `esp_err_t` para indicar se a operação teve sucesso ou qual falha exata aconteceu (falta de memória, pino inválido, timeout, etc.), deixando os ponteiros passados como argumento para devolver os dados reais.

Para evitar escrever `if (err != ESP_OK)` em toda chamada de inicialização, usa-se a macro `ESP_ERROR_CHECK(funcao())`: se o retorno for diferente de zero (`ESP_OK`), ela imprime o nome do arquivo, a linha, o código do erro no monitor serial e reinicia o chip de forma controlada.

- Type: `esp_err_t`

Constantes e Macros:

- `ESP_OK` (valor `0`, sucesso)
- `ESP_FAIL` (valor `-1`, erro genérico)
- `ESP_ERR_NO_MEM` (sem memória RAM)
- `ESP_ERROR_CHECK()` (macro de verificação)

Exemplo:

```c
#include "esp_err.h"
#include "esp_log.h"
#include "nvs_flash.h"
#include "driver/gpio.h"

void app_main(void) 
{
    // Forma Manual: Captura o código de retorno para tratar o erro no código
    esp_err_t resultado = gpio_set_direction(
        GPIO_NUM_2, 
        GPIO_MODE_OUTPUT
    );

    if (resultado == ESP_OK) 
    {
        ESP_LOGI(
            "GPIO", 
            "Pino configurado com sucesso!"
        );
    } 
    else if (resultado == ESP_ERR_INVALID_ARG) 
    {
        ESP_LOGE("GPIO", "Erro: Numero de pino invalido!");
    }

    // Forma Automática (Padrão): Usa a macro ESP_ERROR_CHECK()
    // Se nvs_flash_init() retornar qualquer coisa diferente de ESP_OK,
    // o ESP32 imprime o erro detalhado no terminal e reinicia sozinho.
    ESP_ERROR_CHECK(nvs_flash_init());
}
```

---

**Evento**

Em vez de deixar o código travado em um loop esperando algo acontecer (como o Wi-Fi conectar ou um pacote chegar), o ESP-IDF funciona por meio de notificações assíncronas chamadas `eventos` (um sistema de Publish/Subscribe interno).

Funciona em três etapas simples:

- A inscrição (Registro): No início do programa, você usa `esp_event_handler_register()` para avisar ao sistema qual função do seu código (handler) deve ser chamada quando aquele aviso específico acontecer.

- O aviso (Publicação): Quando um driver ou serviço muda de estado (por exemplo, o Wi-Fi conectou no roteador), ele dispara um aviso para um barramento central chamado `Event Loop`.

- A reação: Assim que o evento ocorre, o ESP-IDF executa a sua função automaticamente, entregando junto os detalhes do que aconteceu (como o número do IP recebido).


Como um evento é identificado:

- Base (`event_base`): O grupo ou categoria do aviso (ex: `WIFI_EVENT` ou `IP_EVENT`).

- **ID (`event_id`):** O acontecimento exato dentro daquele grupo.


Exemplos comuns:

- `WIFI_EVENT_STA_START`: A interface Wi-Fi da placa terminou de ligar e está pronta para tentar conexão.

- `WIFI_EVENT_STA_CONNECTED`: O ESP32 conseguiu se conectar ao roteador.

- `IP_EVENT_STA_GOT_IP`: O roteador entregou um endereço IP para a placa, indicando que já há acesso à rede.


Exemplo:

```c
#include "esp_event.h"
#include "esp_wifi.h"
#include "esp_log.h"

// A função (handler) que será executada automaticamente quando o evento acontecer
static void meu_handler_wifi(
    void* arg, 
    esp_event_base_t event_base,
    int32_t event_id, 
    void* event_data
) 
{
    // Verifica se o aviso veio do grupo Wi-Fi e se o ID é "conectado"

    if (
        event_base == WIFI_EVENT &&
        event_id == WIFI_EVENT_STA_CONNECTED
    ) 
    {
        ESP_LOGI(
            "WIFI", 
            "Conectado ao roteador com sucesso!"
        );
    }

    // Verifica se o aviso veio do grupo IP e se o ID é "recebeu IP"
    else if (
        event_base == IP_EVENT &&
        event_id == IP_EVENT_STA_GOT_IP
    ) 
    {
        ESP_LOGI(
            "WIFI", 
            "Endereço IP recebido! Pronto para usar a rede."
        );
    }
}

void app_main(void) 
{
    // Cria o barramento central de eventos (Event Loop)
    esp_event_loop_create_default();

    // Inscreve a função 'meu_handler_wifi' para ouvir os eventos de Wi-Fi e IP
    esp_event_handler_register(
        WIFI_EVENT, 
        WIFI_EVENT_STA_CONNECTED, 
        &meu_handler_wifi, 
        NULL
    );

    esp_event_handler_register(
        IP_EVENT, 
        IP_EVENT_STA_GOT_IP, 
        &meu_handler_wifi, 
        NULL
    );
}
```

---

**sdkconfig**

O `sdkconfig` é o arquivo central de configuração do projeto, gerado e editado de forma visual pelo comando `idf.py menuconfig`. Nele ficam guardadas todas as escolhas de hardware, tamanho de buffers, ativação de Bluetooth/Wi-Fi, velocidade de clock e logs.


Durante a compilação, o sistema de build converte automaticamente cada linha desse arquivo em um header C (`sdkconfig.h`) cheio de macros com o prefixo `CONFIG_`. Isso permite habilitar ou desabilitar trechos inteiros de código em tempo de compilação sem precisar alterar o código-fonte.


Exemplos:

- `CONFIG_ESP_DEFAULT_CPU_FREQ_MHZ` (clock da CPU em 160 ou 240 MHz)

- `CONFIG_ESP_MAIN_TASK_STACK_SIZE` (bytes reservados para a `app_main`)

- `CONFIG_LOG_DEFAULT_LEVEL` (nível de detalhe dos logs)

---

Quase todo periférico segue o mesmo caminho:

- Uma struct `..._config_t` descreve o que se quer
- Uma função aplica a configuração
- As outras funções usam o resultado

Exemplo:

```c
gpio_config_t cfg = 
{
    // qual pino
    .pin_bit_mask = 1ULL << GPIO_NUM_2,

    // como saída
    .mode = GPIO_MODE_OUTPUT,
};

// aplica
gpio_config(&cfg);

// usa
gpio_set_level(GPIO_NUM_2, 1);

```

> Os campos que não aparecem no inicializador ficam com `0`, que é o valor padrão seguro de quase todas as structs do ESP-IDF

---

## Ciclo de Vida: Criar e Destruir com Handle (`new` / `del`)

Nos drivers mais recentes do ESP-IDF (a partir da versão 5.x), os periféricos são tratados como recursos dinâmicos na memória. Eles seguem um ciclo de vida explícito de **alocação, uso e liberação**, funcionando sob a mesma lógica do par `malloc()` e `free()` em C:

- Criação (`*_new_*`): Aloca memória RAM para gerenciar o recurso, aplica a struct de configuração no hardware e preenche o handle através do seu endereço (`&handle`).

- Uso: Todas as operações seguintes recebem o handle por valor (`handle`, sem `&`) para saber qual instância física acessar.

- Destruição (`*_del_*`): Desliga o periférico para economizar energia, libera a RAM alocada (evitando *memory leaks*) e deixa o hardware livre para ser reconfigurado novamente caso necessário.

Exemplo:

```c
#include "esp_adc/adc_oneshot.h"

void ciclo_vida_adc(void) 
{
    // 1. Declara o handle vazio que vai identificar o conversor analógico
    adc_oneshot_unit_handle_t handle_adc;

    // Preenche a struct de configuração da unidade ADC1
    adc_oneshot_unit_init_cfg_t config_unidade = {
        .unit_id = ADC_UNIT_1
    };

    // 2. CRIAÇÃO (equivalente ao malloc): Inicializa o hardware e preenche o handle (&)
    adc_oneshot_new_unit(&config_unidade, &handle_adc);

    // 3. USO: Passa o handle por valor para ler a voltagem do canal 6 (GPIO 34)
    int valor_lido = 0;
    adc_oneshot_read(handle_adc, ADC_CHANNEL_6, &valor_lido);

    // 4. DESTRUIÇÃO (equivalente ao free): Desliga o periférico e libera a RAM
    adc_oneshot_del_unit(handle_adc);
}

```

---

## Convenção de Nomes do FreeRTOS

O FreeRTOS adota uma variação da Notação Húngara no início do nome de suas funções, variáveis e macros. Ao bater o olho nas primeiras letras de um comando, você já descobre qual tipo de dado ele retorna ou representa, sem precisar consultar a documentação:

- `x` (Retorna um status `BaseType_t` ou um Handle): Indica que a função devolve um código de sucesso/falha (como `pdPASS` ou `pdFAIL`) ou uma referência para um recurso criado na memória.
  - Exemplos: `xTaskCreate()` (cria uma task e retorna se deu certo), `xQueueReceive()` (tenta ler um dado de uma fila).

- `v` (Retorna `void` / Sem retorno): Indica funções que apenas executam uma ação ou pausa e não devolvem nenhum valor para o código.
  - Exemplos: `vTaskDelay()` (pausa a task atual), `vTaskDelete()` (encerra e apaga uma task da memória).

- `ux` (Retorna `UBaseType_t` / Inteiro sem sinal): O `u` vem de *unsigned* (apenas números positivos). É usado em funções que devolvem contagens, tamanhos ou quantidades.
  - Exemplos: `uxTaskGetStackHighWaterMark()` (retorna quantos bytes livres ainda restam na memória *stack* de uma task).

- `pd` (Constantes e macros portáveis): Vem de *Project Definitions*. São valores fixos ou fórmulas auxiliares que funcionam de forma idêntica em qualquer microcontrolador onde o FreeRTOS rode.
  - Exemplos: `pdTRUE` / `pdFALSE` (verdadeiro/falso), `pdMS_TO_TICKS(1000)` (converte 1000 milissegundos na quantidade equivalente de ciclos internos do sistema).

- `port` (Macros específicas do hardware/processador): Vem de *Port* (a adaptação do FreeRTOS para a arquitetura específica do chip, como Xtensa ou RISC-V no ESP32).

    - Exemplos: `portMAX_DELAY` (valor máximo de espera infinita em travas ou filas), `portYIELD_FROM_ISR()` (força a troca imediata de task ao sair de uma interrupção de hardware).

---

## Estruturas e Tipos Principais (Mapa de Referência)

Resumo dos tipos de dados (`*_t`) mais presentes no dia a dia com ESP-IDF e os arquivos dedicados onde cada um é aprofundado:

- **`esp_err_t`** (`system/errors.md`): Guarda o código de status retornado por quase toda função do framework (`ESP_OK` para sucesso ou uma constante específica de erro).

- **`gpio_num_t`** (`gpio/gpio.md`): Representa o número físico de uma porta GPIO do chip (ex: `GPIO_NUM_2`, `GPIO_NUM_13`).

- **`gpio_config_t`** (`gpio/functions/gpio_config.md`): Estrutura de configuração usada para definir direção, pull-up/pull-down e interrupções de um ou mais pinos simultaneamente.

- **`TickType_t`** (`freertos/delays-and-ticks.md`): Guarda uma contagem de *ticks* (a unidade básica de tempo do relógio interno do FreeRTOS, geralmente 1 tick = 1 ms ou 10 ms).

- **`TaskHandle_t`** (`freertos/tasks.md`): Identificador opaco de uma task ativa, usado para pausar, retomar, alterar prioridade ou deletar aquela task.

- **`QueueHandle_t`** (`freertos/queues.md`): Identificador de uma **fila (FIFO)** usada para enviar dados de forma segura de uma task para outra sem conflito de memória.

- **`SemaphoreHandle_t`** (`freertos/semaphores.md`): Identificador de um **semáforo ou mutex**, usado para sinalizar eventos entre tasks ou trancar um recurso compartilhado (como o barramento I2C) para que duas tasks não o usem ao mesmo tempo.

- **`EventGroupHandle_t`** (`freertos/event-groups.md`): Identificador de um conjunto de bits de sinalização (*flags*), permitindo que uma task espere várias condições diferentes acontecerem antes de prosseguir.

- **`esp_timer_handle_t`** (`system/timers.md`): Identificador de um timer de alta precisão (em microssegundos), usado para agendar execuções periódicas sem depender do ritmo do FreeRTOS.

- **`nvs_handle_t`** (`nvs/nvs.md`): Identificador de um *namespace* aberto na memória flash não volátil (NVS) para gravar e ler configurações permanentes.

- **`wifi_config_t`** (`wifi/station.md`): Estrutura de configuração que guarda as credenciais (nome da rede `SSID`, senha e modo de segurança) para conectar ou criar uma rede Wi-Fi.

- **`esp_event_base_t`** (`events/events.md`): Identifica a família ou categoria de origem de um evento assíncrono no sistema (ex: `WIFI_EVENT` ou `IP_EVENT`).

---

## Exemplo de controle de módulos por meios da GPIO Com Biblioteca ESP-IDF

- Controlando um servo motor (Saída PWM): Conecte o fio marrom (negativo) ao pino GND do ESP32, o fio vermelho (alimentação) ao pino VIN/5V e o fio laranja (sinal) ao pino GPIO 13. No programa em ESP-IDF, você primeiro preenche uma `struct` de configuração em C definindo o pino `GPIO_NUM_13` e aplica essa ficha passando seu endereço para a função `ledc_channel_config()`. Em seguida, os comandos `ledc_set_duty()` e `ledc_update_duty()` traduzem o valor correspondente a 90 graus em pulsos elétricos exatos de 3,3V com duração de 1,5 milissegundos repetidos 50 vezes por segundo na GPIO 13, sinal que o circuito interno do motor lê para girar seu eixo exatamente até o meio.

```c
#include "driver/ledc.h"

// Preenche a struct com as configurações da porta

ledc_channel_config_t ficha_canal = {
    // Porta física onde vai sair o sinal
    .gpio_num = GPIO_NUM_13,

    // Modo de operação do timer
    .speed_mode = LEDC_LOW_SPEED_MODE,

    // Canal interno que vai controlar esse pino
    .channel = LEDC_CHANNEL_0,
    
    // Relógio (timer) que dita os 50 Hz
    .timer_sel = LEDC_TIMER_0,

    // Começa desligado (0 pulsos)
    .duty = 0,

    // Ponto de início do pulso no ciclo
    .hpoint = 0
};

// Entrega o endereço da ficha (&) para o ESP-IDF aplicar no hardware
ledc_channel_config(&ficha_canal);

```

- Lendo um sensor de luz LDR (Entrada Analógica): Ligue o pino GND do sensor ao GND da placa, o pino VCC ao 3V3 (energia) e o pino de sinal (AO) à porta GPIO 34. No código em ESP-IDF, você primeiro preenche uma `struct` de configuração definindo os parâmetros de leitura e aplica essa ficha passando seu endereço para a função `adc_oneshot_config_channel()`, habilitando o canal analógico que já é fisicamente ligado à `GPIO_NUM_34` (`ADC_CHANNEL_6`). Em seguida, o comando `adc_oneshot_read()` mede a voltagem que chega do sensor (de 0V no escuro a 3,3V na luz forte), transformando essa energia em um número de 0 a 4095 que mostra ao programa o nível de claridade do ambiente.

```c
#include "esp_adc/adc_oneshot.h"

// Preenche a struct com os parâmetros de leitura do canal analógico
adc_oneshot_chan_cfg_t ficha_sensor = {
    // Define a faixa de tensão lida (até aproximadamente 3,3V no ESP32)
    .atten = ADC_ATTEN_DB_12,

    // Define a resolução máxima (12 bits = números de 0 a 4095)
    .bitwidth = ADC_BITWIDTH_DEFAULT
};

// Entrega o endereço da ficha (&) para configurar o ADC_CHANNEL_6 (GPIO 34)
adc_oneshot_config_channel(
    adc1_handle, 
    ADC_CHANNEL_6, 
    &ficha_sensor
);

// Lê a voltagem da GPIO 34 e guarda o número convertido (0 a 4095) na variável
int valor_luz;
adc_oneshot_read(
    adc1_handle, 
    ADC_CHANNEL_6, 
    &valor_luz
);

```
---

## Como O Programa Roda

Quando a placa é energizada ou resetada, o ESP32 não pula direto para o seu código. O chip executa uma cadeia sequencial de inicialização para preparar o hardware e o sistema operacional antes de chamar a sua função principal:

- Bootloader da ROM: Gravado permanentemente no chip de fábrica; verifica os pinos de inicialização (*strapping pins*) e carrega o próximo estágio a partir da memória flash.

- Bootloader do ESP-IDF: Gravado na flash no endereço `0x1000`; inicializa as configurações básicas de hardware e lê a tabela de partições.

- Tabela de partições: Gravada na flash no endereço `0x8000`; funciona como um mapa que diz onde o firmware, os dados NVS e outros arquivos estão armazenados na memória.

- Firmware: Gravado na flash no endereço `0x10000`; configura a memória RAM, ajusta os clocks da CPU e inicia o escalonador do FreeRTOS.

- Main Task: Task criada automaticamente pelo sistema operacional com a única missão de invocar o ponto de entrada da sua aplicação.

- `app_main()`: A função onde o seu código finalmente começa a rodar.

---

>  Contexto de execução: O `app_main()` roda dentro de uma task padrão chamada `main`, iniciada com prioridade `1` e pilha (stack) de `3584` bytes por padrão (configurável via `sdkconfig`).

> Término do `app_main()`: Diferente de uma task comum criada manualmente por você, o `app_main()` é chamado por uma task interna do ESP-IDF que executa `vTaskDelete(NULL)` automaticamente logo após o retorno. Por isso, quando o `app_main()` chega ao fim, apenas a task `main` é encerrada, todas as outras tasks que ela criou continuam rodando normalmente e o chip não reinicia.

> Execução ociosa: Se o `app_main()` terminar sem ter criado nenhuma outra task (e sem loop infinito), o chip não trava nem desliga; ele apenas permanece em estado ocioso (idle), rodando apenas as tarefas internas de manutenção do FreeRTOS.

> Referência detalhada: O passo a passo completo do boot, incluindo os logs exibidos por cada estágio no monitor serial, está documentado em `concepts/boot.md`.

---

## Criando um projeto

```bash
cd ~/projetos
# cria a pasta pisca com um main.c vazio
idf.py create-project pisca
cd pisca
# escolhe o chip (precisa ser executado antes do primeiro build)
idf.py set-target esp32
```

```text
pisca/
├── CMakeLists.txt         →  o projeto, aponta para o build system do ESP-IDF
├── main/
│   ├── CMakeLists.txt     →  o componente main, lista os .c
│   └── pisca.c            →  o seu código, com o app_main
├── sdkconfig              →  gerado no set-target e no menuconfig
└── build/                 →  gerado no build, com o firmware .bin
```

```cmake
# CMakeLists.txt da raiz
cmake_minimum_required(VERSION 3.16)
include($ENV{IDF_PATH}/tools/cmake/project.cmake)
project(pisca)
```

```cmake
# main/CMakeLists.txt
idf_component_register(SRCS "pisca.c"
                       INCLUDE_DIRS ".")
```

- Todo `.c` novo dentro de `main/` precisa entrar no `SRCS` do `main/CMakeLists.txt`

- O componente `main` enxerga os headers de todos os componentes do ESP-IDF sem configuração extra. Componentes criados por você precisam listar o que usam em `REQUIRES` (ver `tooling/build-system.md`)

---

## Compilar, gravar e monitorar

Com a placa ligada no USB:

```bash
# compila tudo e gera build/pisca.bin
idf.py build
# grava bootloader, partições e firmware
idf.py -p /dev/cu.usbserial-0001 flash
# mostra a saída serial da placa
idf.py -p /dev/cu.usbserial-0001 monitor
# as três etapas em um comando só
idf.py -p /dev/cu.usbserial-0001 flash monitor
```

---

## Comandos Principais do `idf.py`

- **`idf.py create-project <nome>`** (`tooling/commands/create-project.md`): Cria a estrutura básica de um novo projeto vazio com `CMakeLists.txt` e pasta `main/`.

- **`idf.py set-target esp32`** (`tooling/commands/set-target.md`): Define qual modelo de chip da família ESP32 será o alvo da compilação (ex: `esp32`, `esp32s3`, `esp32c3`).

- **`idf.py menuconfig`** (`tooling/commands/menuconfig.md`): Abre o menu visual no terminal para ajustar configurações do projeto e gerar o arquivo `sdkconfig`.

- **`idf.py build`** (`tooling/commands/build.md`): Compila o código-fonte, o bootloader e a tabela de partições, gerando os arquivos binários do firmware.

- **`idf.py -p PORTA flash`** (`tooling/commands/flash.md`): Grava os binários compilados na memória flash da placa conectada à porta serial especificada (ex: `/dev/ttyUSB0` ou `COM3`).

- **`idf.py -p PORTA monitor`** (`tooling/commands/monitor.md`): Abre o monitor serial no terminal para visualizar os logs (`ESP_LOGI`, `printf`) enviados pela placa em tempo real (saia com `Ctrl + ]`).

- **`idf.py size`** (`tooling/commands/size.md`): Exibe um relatório detalhado de quanto espaço de memória Flash e RAM o firmware compilado está ocupando.

- **`idf.py fullclean`** (`tooling/commands/fullclean.md`): Apaga completamente a pasta `build/` e os arquivos temporários, forçando uma recompilação limpa do zero.

- **`idf.py -p PORTA erase-flash`** (`tooling/commands/erase-flash.md`): Limpa totalmente a memória flash da placa (apagando firmware, partições e dados salvos na NVS).

- **`idf.py add-dependency <nome>`** (`tooling/commands/add-dependency.md`): Baixa e adiciona automaticamente um componente externo do registro oficial da Espressif ao projeto.

- Para sair do monitor aperte `Ctrl+]`

- O `idf.py` aceita vários comandos na mesma linha e roda na ordem escrita. `flash` já faz o `build` antes, se algo mudou

---

## Encontrando a porta serial

```bash
# macOS, antes e depois de ligar a placa
ls /dev/cu.*
# /dev/cu.usbserial-0001, /dev/cu.SLAB_USBtoUART ou /dev/cu.wchusbserial...

# Linux
ls /dev/ttyUSB*
# /dev/ttyUSB0
sudo usermod -aG dialout $USER   # permissão para usar a porta, vale depois de logar de novo
```

- A porta que aparece só depois de ligar a placa é a dela

- Se nada aparecer, o cabo pode ser só de energia, sem os fios de dados, ou falta o driver do chip USB serial da placa (CP210x ou CH340)

- Se o `flash` ficar parado em `Connecting........`, segure o botão `BOOT` da placa até a gravação começar (ver `tooling/serial-port.md`)

---

## Implementação base

Um fluxo completo com as peças que aparecem em quase todo firmware: 

- Um pino de saída
- Um pino de entrada com interrupção
- Uma fila entre a interrupção e uma task
- Uma task em loop e logs no monitor

O LED pisca sozinho, e cada aperto no botão `BOOT` alterna entre piscar devagar e piscar rápido:

```c
#include <stdbool.h>
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "freertos/queue.h"
#include "driver/gpio.h"
#include "esp_log.h"

#define PINO_LED      GPIO_NUM_2
// botão BOOT da placa
#define PINO_BOTAO    GPIO_NUM_0
#define DEBOUNCE_MS   200

static const char *TAG = "pisca";
static QueueHandle_t fila_botao;

// roda no contexto de interrupção, precisa ser curta e ficar na IRAM
static void IRAM_ATTR botao_isr(void *arg)
{
    TickType_t agora = xTaskGetTickCountFromISR();
    BaseType_t acordou_task = pdFALSE;

    xQueueSendFromISR(
        fila_botao, 
        &agora, 
        &acordou_task
    );

    if (acordou_task)
    {
        // troca já para a task que recebeu o evento
        portYIELD_FROM_ISR();
    }
}

static void tarefa_led(void *arg)
{
    int periodo_ms = 500;
    bool aceso = false;
    TickType_t ultimo_aperto = 0;
    TickType_t aperto;

    while (true) {
        // espera um aperto por até periodo_ms. Se o tempo acabar, é hora de piscar
        if (
            xQueueReceive(
                fila_botao, 
                &aperto, 
                pdMS_TO_TICKS(periodo_ms)
            ) == pdTRUE
        ) 
        {
            // o botão gera vários pulsos em um aperto, ignora os muito próximos
            if (aperto - ultimo_aperto < pdMS_TO_TICKS(DEBOUNCE_MS)) 
            {
                continue;
            }
            ultimo_aperto = aperto;

            periodo_ms = (periodo_ms == 500) ? 100 : 500;
            ESP_LOGI(
                TAG, 
                "botão apertado, período agora é %d ms", 
                periodo_ms
            );
            continue;
        }

        aceso = !aceso;
        gpio_set_level(PINO_LED, aceso);
    }
}

void app_main(void)
{
    gpio_config_t led = 
    {
        .pin_bit_mask = 1ULL << PINO_LED,
        .mode = GPIO_MODE_OUTPUT,
    };
    ESP_ERROR_CHECK(gpio_config(&led));

    gpio_config_t botao = {
        .pin_bit_mask = 1ULL << PINO_BOTAO,

        .mode = GPIO_MODE_INPUT,

        // solto lê 1, apertado lê 0
        .pull_up_en = GPIO_PULLUP_ENABLE,

        // interrompe na passagem de 1 para 0
        .intr_type = GPIO_INTR_NEGEDGE,
    };
    ESP_ERROR_CHECK(gpio_config(&botao));

    fila_botao = xQueueCreate(10, sizeof(TickType_t));
    if (fila_botao == NULL) 
    {
        ESP_LOGE(TAG, "sem memória para a fila");
        return;
    }

    ESP_ERROR_CHECK(gpio_install_isr_service(0));
    ESP_ERROR_CHECK(gpio_isr_handler_add(PINO_BOTAO, botao_isr, NULL));

    xTaskCreate(tarefa_led, "tarefa_led", 2048, NULL, 5, NULL);

    ESP_LOGI(TAG, "pronto, aperte o botão BOOT");
    // o app_main termina aqui, e a tarefa_led continua rodando
}
```

Rodando na placa:

```bash
idf.py create-project pisca
cd pisca
# cole o código acima em main/pisca.c
idf.py set-target esp32
idf.py -p /dev/cu.usbserial-0001 flash monitor
```

```text
I (31) boot: ESP-IDF v5.5 2nd stage bootloader
...
I (290) main_task: Started on CPU0
I (300) main_task: Calling app_main()
I (300) pisca: pronto, aperte o botão BOOT
I (300) main_task: Returned from app_main()
I (4120) pisca: botão apertado, período agora é 100 ms
I (6870) pisca: botão apertado, período agora é 500 ms
```

- Cada linha do log tem o nível (`I` de info), o tempo em milissegundos desde o boot entre parênteses e a tag

- Se a sua placa não tem LED no GPIO 2, ligue um LED com um resistor de 220 a 330 ohms entre o GPIO 2 e o GND

- O botão `BOOT` só serve como botão comum depois que o firmware já iniciou. Segurado durante o reset, ele coloca o chip no modo de gravação

> O que cada peça faz, em detalhe: a interrupção e o `IRAM_ATTR` em `gpio/interrupts.md`, a fila em `freertos/queues.md`, a task e o tamanho da pilha em `freertos/tasks.md`, o `ESP_ERROR_CHECK` em `system/errors.md` e os logs em `system/logging.md`

---

## Especificações de execução

- **Tick do FreeRTOS**: o relógio do sistema bate `100` vezes por segundo por padrão, então `1` tick é `10 ms` e nenhum `vTaskDelay` espera menos que isso. Sempre converta milissegundos com `pdMS_TO_TICKS` (ver `freertos/delays-and-ticks.md`)

- **Pilha em bytes**: no ESP-IDF o tamanho da pilha passado para o `xTaskCreate` é em **bytes**, e não em palavras como no FreeRTOS original. Uma task com pilha pequena demais causa `stack overflow` e reinicia o chip

- **Dois núcleos**: as tasks podem rodar em qualquer um dos dois núcleos ao mesmo tempo, então dados compartilhados entre tasks precisam de mutex ou fila (ver `freertos/semaphores.md`)

- **Watchdog**: uma task que fica em um loop sem nenhum `vTaskDelay` ou espera impede a task de ociosidade de rodar, e depois de alguns segundos o watchdog mostra `task_wdt: Task watchdog got triggered` no monitor (ver `concepts/common-mistakes.md`)

- **Interrupções**: o código de uma ISR não pode esperar, não pode usar `printf` nem `ESP_LOGx`, e só chama funções do FreeRTOS terminadas em `FromISR` (ver `gpio/interrupts.md`)

- **Saída padrão**: `printf` e `ESP_LOGx` escrevem na UART0, que é a mesma porta USB usada para gravar. É essa saída que o `idf.py monitor` mostra

- **Reinício em caso de erro**: um `ESP_ERROR_CHECK` que falha, um acesso a ponteiro inválido ou um stack overflow fazem o chip mostrar o erro no monitor e reiniciar sozinho. O monitor decodifica os endereços do backtrace em nomes de função e linhas do código

- **Memória**: não existe memória virtual nem swap. O `malloc` usa os cerca de 300 KB de heap livres, e um vazamento faz o chip falhar depois de horas rodando (ver `concepts/memory.md`)

---

## Mapa da documentação

- **`concepts/`**: Hardware, pinos, boot, `app_main`, memória, componentes, `sdkconfig` e erros comuns.

- **`tooling/`**: Instalação, estrutura do projeto, build system, porta serial, partições e cada comando do `idf.py` em `tooling/commands/`.

- **`system/`**: Erros (`esp_err_t`), logs, timers de alta resolução, sleep, reinício e informações do chip.

- **`freertos/`**: Tasks, delays e ticks, filas, semáforos e mutex, event groups e o uso em interrupções.

- **`gpio/`**: Pinos de saída e de entrada, resistores de pull e interrupções.

- **`ledc/`**: PWM para controlar brilho de LED, motores e servos, e fade por hardware.

- **`adc/`**: Leitura de tensões analógicas, atenuação e calibração.

- **`uart/`**: Comunicação serial com outros dispositivos.

- **`i2c/`**: Barramento I2C para sensores e displays.

- **`nvs/`**: Guardar valores na flash que sobrevivem ao reinício.

- **`events/`**: O loop de eventos usado pelo Wi-Fi e por componentes do programa.

- **`wifi/`**: Conectar o ESP32 em uma rede Wi-Fi como estação.

- **`http/`**: Fazer requisições HTTP depois de conectado.

- **`spi/`**: Barramento SPI para cartões SD, displays e sensores rápidos.

- **`storage/`**: Cartão SD com sistema de arquivos FAT, usado com `fopen`, `fprintf` e `fclose`.

- **`rmt/`**: Gerar e medir sequências de pulsos com precisão de microssegundos, para controle remoto IR, DHT e motor de passo.

- **`devices/`**: Ligação e código de cada componente externo: relé, MOSFET, ponte H, servo, motor de passo, sensores, LCD, RTC e HC-05.

---

> Cada diretório tem uma nota com o mesmo nome dele, como `gpio/gpio.md`, que apresenta o assunto e lista as outras notas

> Cada função tem sua nota em `functions/` dentro do diretório do componente, com o nome exato da função, como `gpio/functions/gpio_set_level.md`

**Veja na ordem**
- `doc/c/iot/esp32/concepts/hardware.md`
- `doc/c/iot/esp32/tooling/installation.md`
- `doc/c/iot/esp32/tooling/project-structure.md`
- `doc/c/iot/esp32/concepts/boot.md`
- `doc/c/iot/esp32/system/errors.md`
- `doc/c/iot/esp32/system/logging.md`
- `doc/c/iot/esp32/gpio/gpio.md`
- `doc/c/iot/esp32/freertos/freertos.md`
- `doc/c/iot/esp32/freertos/tasks.md`
- `doc/c/iot/esp32/freertos/queues.md`
- `doc/c/iot/esp32/gpio/interrupts.md`
- `doc/c/iot/esp32/ledc/ledc.md`
- `doc/c/iot/esp32/adc/adc.md`
- `doc/c/iot/esp32/nvs/nvs.md`
- `doc/c/iot/esp32/events/events.md`
- `doc/c/iot/esp32/wifi/wifi.md`
- `doc/c/iot/esp32/http/http.md`
- `doc/c/iot/esp32/spi/spi.md`
- `doc/c/iot/esp32/storage/storage.md`
- `doc/c/iot/esp32/rmt/rmt.md`
- `doc/c/iot/esp32/devices/devices.md`

