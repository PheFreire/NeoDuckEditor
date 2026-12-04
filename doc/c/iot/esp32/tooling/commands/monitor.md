**idf.py monitor**

> ferramenta de linha de comando, vem com o ESP-IDF

O `idf.py monitor` abre a porta serial e mostra no terminal tudo que o firmware escreve com `printf` e `ESP_LOGx`, colorindo os logs por nível e traduzindo os endereços de um erro em nome de função, arquivo e linha do código

```bash
idf.py -p PORTA monitor
```

- `-p PORTA`: a porta serial da placa

- Abrir o monitor reinicia a placa, para mostrar a saída desde o boot

---

| Atalho | Ação |
|--------|------|
| `Ctrl+]` | sai do monitor |
| `Ctrl+T` seguido de `Ctrl+R` | reinicia a placa |
| `Ctrl+T` seguido de `Ctrl+F` | compila e grava de novo sem sair |
| `Ctrl+T` seguido de `Ctrl+A` | compila e grava só o app |
| `Ctrl+T` seguido de `Ctrl+Y` | pausa e retoma a saída |
| `Ctrl+T` seguido de `Ctrl+H` | lista todos os atalhos |

---

**O que ele faz com a saída**

```text
I (300) pisca: pronto            →  verde, info
W (310) pisca: bateria fraca     →  amarelo, aviso
E (320) pisca: falha no sensor   →  vermelho, erro
```

```text
Backtrace: 0x400d1234:0x3ffb5670 0x400d5678:0x3ffb5690
--- 0x400d1234: ler_sensor at /projeto/main/pisca.c:27
--- 0x400d5678: app_main at /projeto/main/pisca.c:41
```

- As linhas com `---` são adicionadas pelo monitor, procurando os endereços no `build/pisca.elf`. Por isso o monitor precisa rodar dentro da pasta do projeto que foi gravado

- O monitor envia o que você digita para a UART0 do chip, que pode ser lido no firmware com `getchar` ou `fgets` no `stdin`

> O monitor e o `flash` disputam a mesma porta. Para gravar de novo sem fechar o monitor, use o `Ctrl+T` seguido de `Ctrl+F`, ou rode sempre `idf.py flash monitor` em um comando só
