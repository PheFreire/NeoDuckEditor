**Motor de passo**

> conceito de eletrônica, vale para qualquer placa

O motor de passo é um motor que gira em ângulos fixos, chamados passos, a cada pulso que recebe, e por isso consegue ir para uma posição exata contando os pulsos enviados, sem precisar de sensor de posição, o que o torna o motor usado em impressoras 3D, CNCs, plotters e posicionadores

> Um motor DC gira enquanto recebe energia, e a posição final depende da carga e da inércia. O motor de passo avança exatamente um passo por pulso, então 200 pulsos são sempre uma volta, desde que o motor não perca passos por excesso de carga ou velocidade

---

**NEMA 17**

NEMA 17 é o tamanho da face do motor, `1.7` polegadas ou cerca de `42 mm` de lado, e não um modelo específico. Dentro do padrão existem motores de corrente, torque e comprimento diferentes:

| Item | Valor típico do NEMA 17 |
|------|-------------------------|
| passos por volta | 200 (1.8 graus por passo) |
| tipo | bipolar, 2 bobinas, 4 fios |
| corrente nominal por bobina | `1.2 A` a `2 A` |
| resistência da bobina | `1.5` a `4` ohms |
| torque de retenção | `0.3 N.m` a `0.6 N.m` (`3 kg.cm` a `6 kg.cm`) |
| tensão de alimentação usada com driver | `12 V` a `24 V` |

- A tensão escrita na etiqueta, como `2.8 V`, é só a corrente nominal vezes a resistência. O driver limita a corrente e permite alimentar com `12 V` ou `24 V`, o que dá mais velocidade

- O que importa na compra é a corrente por bobina, que precisa caber no driver

---

**Bobinas**

O motor bipolar tem duas bobinas independentes, A e B, com dois fios cada:

```text
bobina A: fio 1A ─╮╭╮╭╮╭─ fio 2A    (ou A+ e A-)
bobina B: fio 1B ─╮╭╮╭╮╭─ fio 2B    (ou B+ e B-)
```

- Para achar os pares, meça a resistência entre os fios com o multímetro. Dois fios da mesma bobina mostram poucos ohms. Fios de bobinas diferentes não mostram ligação

- Outra forma: com o motor solto, junte dois fios. Se o eixo ficar mais difícil de girar com a mão, eles são da mesma bobina

- A cor dos fios muda entre fabricantes. Não confie na cor sem medir

- Inverter os dois fios de **uma** bobina inverte o sentido de rotação. Misturar fios de bobinas diferentes faz o motor só tremer

---

**Como o passo acontece**

O driver energiza as bobinas em sequência, e o rotor magnético se alinha com o campo de cada uma:

```text
passo 1:  A+  →  rotor alinha com A
passo 2:  B+  →  rotor avança 1.8 graus
passo 3:  A-  →  rotor avança mais 1.8 graus
passo 4:  B-  →  rotor avança mais 1.8 graus
```

- O microcontrolador não faz essa sequência. Ele manda um pulso de STEP para cada passo e um nível em DIR para o sentido, e o driver cuida das bobinas (ver `a4988.md`)

- Com microstepping, o driver divide cada passo em até 16 partes, variando a corrente das duas bobinas aos poucos. O movimento fica mais suave e silencioso

---

**Velocidade e torque**

| Velocidade | Comportamento |
|------------|---------------|
| parado e energizado | torque de retenção máximo, o eixo fica travado |
| baixa | torque alto, vibração e ruído em algumas faixas |
| média | torque caindo |
| alta | torque baixo, o motor perde passos ou para |

- A velocidade é a frequência dos pulsos de STEP. Com 200 passos por volta, `200` pulsos por segundo dão `1` volta por segundo, `60 rpm`

- O motor não arranca direto em alta velocidade. Partindo do zero com pulsos rápidos, ele só treme e não gira. A velocidade precisa subir em rampa, chamada aceleração

- Uma tensão de alimentação maior, `24 V` no lugar de `12 V`, mantém o torque em velocidades mais altas

---

**Perda de passos**

O motor não sabe onde está. Se ele perder passos por excesso de carga, velocidade sem rampa ou corrente baixa, a posição que o código calcula deixa de ser a real:

- Use rampas de aceleração e desaceleração

- Ajuste a corrente do driver para a corrente do motor

- Para saber a posição inicial, use uma chave de fim de curso e leve o motor até ela no início do programa, chamado homing

---

**Calor**

O motor de passo consome corrente mesmo parado, para manter o torque de retenção:

- Um NEMA 17 em uso normal fica quente, em torno de `50` a `70` graus na carcaça. Isso é esperado

- Se não precisa segurar a posição parado, desligue o driver pelo pino ENABLE entre os movimentos. O motor esfria e o consumo cai a quase zero

> Nunca desligue ou ligue os fios do motor com o driver alimentado. O pico de tensão da bobina queima o driver na hora
