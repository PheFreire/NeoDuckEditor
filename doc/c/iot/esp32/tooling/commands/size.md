**idf.py size**

> ferramenta de linha de comando, vem com o ESP-IDF

O `idf.py size` mostra quanto de cada memória do ESP32 o firmware ocupa, separando a flash, a IRAM e a DRAM, o que ajuda a saber se o firmware vai caber e quanto sobra de RAM para a heap

```bash
idf.py size
idf.py size-components    # o mesmo, separado por componente
idf.py size-files         # o mesmo, separado por arquivo objeto
```

---

```text
Total sizes:
Used static DRAM:   11000 bytes ( 169736 remain, 6.1% used)
      .data size:    9000 bytes
      .bss  size:    2000 bytes
Used static IRAM:   52000 bytes (  79072 remain, 39.7% used)
Used Flash Code:   100000 bytes
Used Flash Rodata:  40000 bytes
Total image size:  201000 bytes (.bin may be padded larger)
```

| Linha | O que é |
|-------|---------|
| `static DRAM` | variáveis globais e `static`, o que sobra vira heap |
| `.data` | variáveis com valor inicial, também ocupam flash |
| `.bss` | variáveis zeradas, só ocupam RAM |
| `static IRAM` | código que roda da RAM, como ISRs e partes do FreeRTOS |
| `Flash Code` | o código normal |
| `Flash Rodata` | constantes e strings |

- Um array global grande aparece no `.bss` e reduz a heap disponível na mesma quantidade

- O `size-components` mostra quais componentes pesam mais. O Wi-Fi e o TCP/IP costumam ser a maior parte do firmware (ver `doc/c/compilers/gcc/advanced/executable-sections.md`)
