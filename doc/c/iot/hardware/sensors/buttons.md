**Botões**

> conceito de eletrônica, vale para qualquer placa

O botão de pressão é uma chave que fecha o contato entre dois terminais enquanto está apertado, e ligado a um pino de entrada com um resistor de pull-up ou pull-down ele faz o pino ler um nível diferente para apertado e solto, sendo a entrada mais simples de um projeto

---

**Botão de 4 pernas**

O botão de protoboard tem 4 pernas, mas só dois contatos. As pernas são ligadas aos pares por dentro:

```text
  1 ──────── 2      1 e 2 sempre ligadas
  │  botão   │
  3 ──────── 4      3 e 4 sempre ligadas

apertado: o par 1 e 2 liga com o par 3 e 4
```

- Use duas pernas em **diagonal**, como 1 e 4. Assim funciona qualquer que seja a orientação do botão

- Usar duas pernas do mesmo par deixa o "botão" sempre fechado

---

**Ligação com pull-up**

```text
3.3 V ──[ 10k ]──┬── pino
                 │
              [botão]
                 │
                GND

solto     →  pino lê 1
apertado  →  pino lê 0
```

- A ligação mais usada, porque muitos microcontroladores têm o pull-up interno e o resistor externo pode ser dispensado

- O botão vai direto do pino ao GND, sem nenhuma tensão a mais no circuito

- Com pull-down, a lógica se inverte: o botão liga o pino ao `3.3 V` e apertado lê `1` (ver `../basics/resistors.md`)

> Nunca ligue um botão do pino direto ao `3.3 V` sem um resistor de pull-down. Solto, o pino flutua e lê valores aleatórios

---

**Bounce**

O contato metálico do botão não fecha de uma vez. Ele bate e volta algumas vezes durante cerca de `1 ms` a `10 ms`:

```text
o que se espera:   ▔▔▔▔▔▔▁▁▁▁▁▁▁▁▁▁
o que acontece:    ▔▔▔▔▔▔▁▔▁▁▔▁▁▁▁▁▁   várias bordas em poucos milissegundos
```

- Uma interrupção por borda vê cada batida como um aperto novo, e um único toque conta como 3 ou 4

- A solução por software é ignorar novas bordas por um tempo depois da primeira, normalmente `20 ms` a `200 ms` (ver `doc/c/iot/esp32/gpio/digital-input.md`)

---

**Debounce por hardware**

Um capacitor entre o pino e o GND, junto com o pull-up, absorve as batidas rápidas:

```text
3.3 V ──[ 10k ]──┬──────┬── pino
                 │      │
              [botão] [100nF]
                 │      │
                GND    GND
```

- Com `10k` e `100 nF`, a constante de tempo é de `1 ms` e as batidas somem quase todas (ver `../basics/capacitors.md`)

- O sinal passa a subir devagar ao soltar o botão. Entradas com histerese, como as do ESP32, lidam bem com isso

> O debounce por software é suficiente na maioria dos projetos. O capacitor ajuda quando o botão fica longe da placa, em fios compridos que captam ruído

---

**Tipos de botão**

| Tipo | Comportamento |
|------|---------------|
| pulsador (tactile switch) | fecha só enquanto está apertado |
| chave de alavanca, gangorra | fica na posição escolhida |
| botão com trava | um aperto liga, outro desliga |
| fim de curso | botão com alavanca, acionado por uma peça em movimento |
| botão de painel com LED | o LED interno tem pernas separadas e precisa de resistor próprio |
