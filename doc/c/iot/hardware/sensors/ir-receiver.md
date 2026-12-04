**Receptor IR de controle remoto**

> conceito de eletrônica, vale para qualquer placa

O receptor IR, como o VS1838B e a família TSOP38xx, é um sensor de três pinos que recebe a luz infravermelha de um controle remoto piscando a `38 kHz`, filtra todo o resto e entrega no pino de saída só a sequência de pulsos que codifica a tecla apertada, que o microcontrolador mede e decodifica

> O controle remoto não manda uma luz contínua. Ele liga e desliga o LED infravermelho 38 mil vezes por segundo em rajadas, e a duração das rajadas e dos intervalos entre elas forma os bits. O receptor tira a portadora de `38 kHz` e devolve só as rajadas como pulsos em nível baixo

---

**Ligação**

```text
VS1838B, com a bolha virada para você

  OUT   GND   VCC
   │     │     │
  pino  GND   3.3 V
```

- A ordem dos pinos muda entre modelos e módulos. Confira a marcação ou a folha de dados antes de ligar, porque inverter VCC e GND queima o receptor

- Funciona com `2.7 V` a `5.5 V`. Alimentado em `3.3 V`, a saída fica no nível certo para o pino

- A saída fica em nível **alto** parada e vai para **baixo** durante cada rajada

---

**Protocolo NEC**

O NEC é o protocolo mais comum em controles de aparelhos baratos e kits para microcontrolador. Uma tecla gera esta sequência na saída do receptor:

```text
  9 ms baixo   4.5 ms alto   32 bits                    final
▁▁▁▁▁▁▁▁▁▁▁▁▁▁▔▔▔▔▔▔▔▔▔▔▔▔▔  ▁▔ ▁▔▔▔ ▁▔ ▁▔▔▔ ...       ▁
```

| Parte | Saída do receptor |
|-------|-------------------|
| início | `9 ms` em baixo, `4.5 ms` em alto |
| bit `0` | `560 us` em baixo, `560 us` em alto |
| bit `1` | `560 us` em baixo, `1690 us` em alto |
| final | `560 us` em baixo |

- O que diferencia `0` de `1` é só a duração do tempo **alto** depois de cada pulso baixo

- Os 32 bits são quatro bytes, cada um enviado do bit menos significativo para o mais significativo

| Byte | Conteúdo |
|------|----------|
| 1 | endereço do aparelho |
| 2 | o endereço invertido, bit a bit |
| 3 | o comando, a tecla apertada |
| 4 | o comando invertido, bit a bit |

- Os bytes invertidos servem de verificação: o comando somado com o comando invertido dá `0xFF`. Uma leitura que não confere é descartada

- Alguns controles usam o NEC estendido, com um endereço de 16 bits no lugar do endereço e do endereço invertido

---

**Código de repetição**

Segurando a tecla, o controle não repete o quadro inteiro. A cada `110 ms` ele manda um código curto:

```text
9 ms baixo, 2.25 ms alto, 560 us baixo
```

- O código de repetição não diz qual tecla é. O programa repete o último comando recebido

---

**Descobrindo os códigos**

Cada controle tem seus próprios comandos. O caminho é ler e anotar:

1. Rode um programa que imprime o endereço e o comando de cada quadro recebido

2. Aperte cada tecla do controle e anote os valores

3. Use os valores anotados como constantes no programa

---

**Outros protocolos**

| Protocolo | Fabricantes | Diferença |
|-----------|-------------|-----------|
| NEC | controles genéricos, muitos aparelhos asiáticos | descrito acima |
| RC5 e RC6 | Philips e outros | codificação Manchester, a borda no meio do bit define o valor |
| SIRC | Sony | 12, 15 ou 20 bits, o tamanho do pulso define o valor |
| ar-condicionado | vários | quadros longos com todo o estado, temperatura e modo |

> Medir larguras de pulso de algumas centenas de microssegundos com precisão é o trabalho do periférico RMT do ESP32 (ver `doc/c/iot/esp32/devices/ir-receiver.md`)
