**Estrutura do projeto**

> organização de arquivos esperada pelo build system do ESP-IDF

Um projeto ESP-IDF é um diretório com um `CMakeLists.txt` na raiz que chama o build system do ESP-IDF, uma pasta `main` que é o componente com o `app_main`, e arquivos gerados pelas ferramentas, como o `sdkconfig` e a pasta `build`

---

```text
pisca/
├── CMakeLists.txt          →  escrito por você, identifica o projeto
├── sdkconfig               →  gerado, as opções escolhidas no menuconfig
├── sdkconfig.defaults      →  opcional, escrito por você, opções versionadas
├── partitions.csv          →  opcional, tabela de partições própria
├── main/
│   ├── CMakeLists.txt      →  escrito por você, lista os .c do componente main
│   ├── idf_component.yml   →  opcional, dependências externas
│   ├── Kconfig.projbuild   →  opcional, opções do projeto no menuconfig
│   └── pisca.c             →  o app_main
├── components/             →  opcional, componentes do projeto
├── managed_components/     →  gerado, componentes baixados
└── build/                  →  gerado, tudo que o build produz
```

| Arquivo | Versionar no git |
|---------|------------------|
| `CMakeLists.txt`, `main/`, `components/` | sim |
| `sdkconfig.defaults`, `partitions.csv` | sim |
| `sdkconfig` | opcional, muitos projetos versionam só o `sdkconfig.defaults` |
| `build/`, `managed_components/` | não |

---

**CMakeLists.txt da raiz**

```cmake
cmake_minimum_required(VERSION 3.16)

# carrega o build system do ESP-IDF, precisa vir antes do project()
include($ENV{IDF_PATH}/tools/cmake/project.cmake)

# o nome do projeto vira o nome do binário: build/pisca.bin
project(pisca)
```

- Essas três linhas são tudo que a raiz precisa. Não se usa `add_executable` nem `target_link_libraries`, o build system do ESP-IDF cria o executável sozinho

**main/CMakeLists.txt**

```cmake
idf_component_register(SRCS "pisca.c" "led.c"
                       INCLUDE_DIRS ".")
```

- `SRCS`: os `.c` do componente. Um `.c` fora dessa lista não é compilado, e as funções dele aparecem como `undefined reference` no link

- `INCLUDE_DIRS`: as pastas com headers que o componente expõe

---

**O que o build gera**

```text
build/
├── bootloader/bootloader.bin            →  gravado em 0x1000
├── partition_table/partition-table.bin  →  gravado em 0x8000
├── pisca.bin                            →  o firmware, gravado em 0x10000
├── pisca.elf                            →  o firmware com os símbolos de debug
├── pisca.map                            →  onde cada função e variável ficou na memória
└── config/sdkconfig.h                   →  as opções como macros CONFIG_
```

- O `.elf` é o que o monitor usa para traduzir os endereços de um backtrace em nomes de função (ver `doc/c/compilers/gcc/advanced/elf.md`)
