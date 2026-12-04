**Arquivos no cartão**

> `stdio.h`, `sys/stat.h`, `dirent.h` e `unistd.h` — pelo VFS do ESP-IDF

Depois de montado, o cartão SD é acessado pelas mesmas funções de arquivo da biblioteca padrão do C e do POSIX, com o caminho começando pelo ponto de montagem, então abrir, escrever, ler, listar, renomear e apagar arquivos funciona como em um programa C no computador, com alguns limites do FAT e do ambiente embarcado

> As funções em si estão nas notas gerais de C, como `doc/c/io/fopen.md` e `doc/c/io/fprintf.md`. Esta nota cobre o que muda no ESP32

---

**Nomes de arquivo**

A configuração padrão do FAT aceita só nomes curtos, no formato 8.3: até 8 caracteres, um ponto e até 3 de extensão:

| Nome | Configuração padrão |
|------|---------------------|
| `dados.csv` | funciona |
| `log01.txt` | funciona |
| `leituras.csv` | funciona, 8 caracteres |
| `leituras_sala.csv` | falha, `fopen` devolve `NULL` |
| `config.json` | falha, extensão de 4 caracteres |

- Para nomes longos, ative no `menuconfig`: `Component config`, `FAT Filesystem support`, `Long filename support`, opção `Long filename buffer in heap`

- O FAT não diferencia maiúsculas e minúsculas. `DADOS.CSV` e `dados.csv` são o mesmo arquivo

---

**Registro de dados em CSV**

O uso mais comum é acrescentar uma linha a cada leitura de sensor. O modo `"a"` abre no fim do arquivo e cria o arquivo se ele não existir:

```c
#include <stdio.h>
#include <stdbool.h>
#include <time.h>
#include <sys/stat.h>

#define ARQUIVO "/sdcard/dados.csv"

static void registrar(float temperatura, float umidade)
{
    struct stat st;
    bool novo = stat(ARQUIVO, &st) != 0 || st.st_size == 0;   // não existe ou está vazio

    FILE *f = fopen(ARQUIVO, "a");
    if (f == NULL) {
        ESP_LOGE(TAG, "não abriu %s", ARQUIVO);
        return;
    }

    if (novo) {
        fprintf(f, "hora,temperatura,umidade\n");   // cabeçalho só em arquivo novo
    }

    char hora[20];
    time_t agora = time(NULL);
    strftime(hora, sizeof(hora), "%Y-%m-%d %H:%M:%S", localtime(&agora));
    fprintf(f, "%s,%.1f,%.1f\n", hora, temperatura, umidade);

    fclose(f);                                      // garante a gravação a cada registro
}
```

- Abrir e fechar a cada registro é a forma mais segura contra quedas de energia, porque nada fica pendente na memória

- O `stat` antes do `fopen` diz se o arquivo já existe e qual o tamanho dele, decidindo se o cabeçalho precisa ser escrito

- O arquivo é aberto depois no computador por qualquer planilha

---

**Mantendo o arquivo aberto**

Com registros muito frequentes, abrir e fechar a cada linha fica lento. O arquivo pode ficar aberto, sincronizando em intervalos:

```c
#include <unistd.h>

FILE *f = fopen("/sdcard/rapido.csv", "a");
int linhas = 0;

while (1) {
    fprintf(f, "%lld,%d\n", esp_timer_get_time(), ler_sensor());

    if (++linhas % 100 == 0) {
        fflush(f);              // da biblioteca para o FatFs
        fsync(fileno(f));       // do FatFs para o cartão
    }
    vTaskDelay(pdMS_TO_TICKS(10));
}
```

- O `fflush` sozinho não basta. Ele passa os dados para o sistema de arquivos, mas o `fsync` é que grava no cartão e atualiza o tamanho do arquivo

- Uma queda de energia perde só as linhas depois do último `fsync`

---

**Listando, renomeando e apagando**

```c
#include <dirent.h>
#include <sys/stat.h>
#include <unistd.h>

// lista o conteúdo da raiz do cartão
DIR *dir = opendir("/sdcard");
if (dir != NULL) {
    struct dirent *e;
    while ((e = readdir(dir)) != NULL) {
        char caminho[300];
        snprintf(caminho, sizeof(caminho), "/sdcard/%s", e->d_name);

        struct stat st;
        if (stat(caminho, &st) == 0) {
            ESP_LOGI(TAG, "%s %s, %ld bytes", S_ISDIR(st.st_mode) ? "pasta" : "arquivo",
                     e->d_name, (long)st.st_size);
        }
    }
    closedir(dir);
}

mkdir("/sdcard/logs", 0775);                          // cria uma pasta
rename("/sdcard/dados.csv", "/sdcard/logs/dia1.csv");   // move e renomeia
unlink("/sdcard/teste.txt");                          // apaga um arquivo
```

- O `rename` falha se o destino já existe. Apague o destino antes com `unlink`

- O FAT não guarda permissões. O `0775` do `mkdir` é ignorado, mas o argumento é obrigatório

- O ESP-IDF não tem diretório atual: todo caminho é absoluto, começando pelo ponto de montagem

---

**Espaço livre**

Antes de gravar por muito tempo, confira o espaço disponível:

```c
uint64_t total, livre;
if (esp_vfs_fat_info("/sdcard", &total, &livre) == ESP_OK) {
    ESP_LOGI(TAG, "%llu MB livres de %llu MB", livre / (1024 * 1024), total / (1024 * 1024));
}
```

> Um arquivo de registro que cresce sem limite acaba enchendo o cartão. Crie um arquivo por dia, com a data no nome, como `20261202.csv`, que ainda cabe no formato 8.3, e apague os mais antigos quando o espaço livre cair abaixo de um limite (ver `functions/esp_vfs_fat_info.md`)
