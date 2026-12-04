**idf.py build**

> ferramenta de linha de comando, vem com o ESP-IDF

O `idf.py build` compila o projeto inteiro, chamando o CMake para configurar e o Ninja para compilar cada componente com o compilador do ESP32, e gera na pasta `build` o bootloader, a tabela de partições e o firmware prontos para gravar

```bash
idf.py build
```

- É o comando padrão. Rodar só `idf.py` dentro do projeto também compila

- O primeiro build compila todos os componentes do ESP-IDF e demora alguns minutos. Os seguintes recompilam só os arquivos que mudaram

---

```text
[1023/1025] Generating binary image from built executable
Generated /Users/voce/projetos/pisca/build/pisca.bin
pisca.bin binary size 0x2b4f0 bytes. Smallest app partition is 0x100000 bytes. 0xd4b10 bytes (83%) free.

Project build complete. To flash, run:
 idf.py flash
```

- A linha do tamanho mostra quanto do espaço da partição de app o firmware usa (ver `../partitions.md`)

---

**Erros de compilação**

Os erros aparecem no formato do gcc, com arquivo, linha e mensagem (ver `doc/c/compilers/gcc/cheatsheet/common-errors.md`):

```text
/Users/voce/projetos/pisca/main/pisca.c:12:5: error: implicit declaration of function 'gpio_set_levl'
```

| Erro | Causa provável |
|------|----------------|
| `No such file or directory` em um header do ESP-IDF | componente faltando no `REQUIRES` de um componente do projeto |
| `undefined reference to` | `.c` faltando no `SRCS` |
| `implicit declaration of function` | nome errado ou header não incluído |
| `-Werror=` em algum aviso | o ESP-IDF trata alguns avisos como erro, como variável não usada |

> O build system compila com `-Wall` e vários avisos viram erro. Uma variável declarada e não usada, comum durante testes, já interrompe o build com `-Werror=unused-variable`

---

**Partes do build**

```bash
idf.py app              # só o firmware, sem bootloader
idf.py bootloader       # só o bootloader
idf.py reconfigure      # roda o CMake de novo, depois de mudar CMakeLists.txt ou sdkconfig.defaults
```
