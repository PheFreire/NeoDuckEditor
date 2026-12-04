**idf.py create-project**

> ferramenta de linha de comando, vem com o ESP-IDF

O `idf.py create-project` cria um diretório com a estrutura mínima de um projeto ESP-IDF, com o `CMakeLists.txt` da raiz, a pasta `main` e um arquivo `.c` com um `app_main` vazio, pronto para ser compilado

```bash
idf.py create-project [-p PASTA] NOME
```

- `NOME`: o nome do projeto, usado na pasta, no `project()` do `CMakeLists.txt` e no nome do `.c`

- `-p PASTA`: onde criar o projeto. Sem ele, cria dentro do diretório atual

---

```bash
idf.py create-project pisca
```

```text
pisca/
├── CMakeLists.txt
└── main/
    ├── CMakeLists.txt
    └── pisca.c
```

```c
// main/pisca.c gerado
#include <stdio.h>

void app_main(void)
{

}
```

> Ele não escolhe o chip. Rode `idf.py set-target esp32` dentro do projeto antes do primeiro build (ver `set-target.md`)

---

**Partindo de um exemplo**

O ESP-IDF traz centenas de exemplos em `$IDF_PATH/examples`. Copiar um deles é uma alternativa ao `create-project`:

```bash
cp -r $IDF_PATH/examples/get-started/blink ~/projetos/
cd ~/projetos/blink
idf.py set-target esp32
idf.py build
```

- `get-started/hello_world` e `get-started/blink` são os mais simples

- `peripherals/` tem um exemplo para cada driver, e `wifi/getting_started/station` mostra a conexão Wi-Fi completa
