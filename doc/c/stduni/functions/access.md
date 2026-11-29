**access**

> `unistd.h`

O `access` confere se um arquivo existe e se o processo tem permissão para ler, escrever ou executar ele, sem abrir o arquivo

```c
#include <unistd.h>

int access(const char *path, int mode);
```

- `path`: o caminho do arquivo ou diretório
- `mode`: o que conferir. Pode ser `F_OK` sozinho ou uma combinação com `|` dos outros
	- `F_OK`: se o arquivo existe
	- `R_OK`: se pode ler
	- `W_OK`: se pode escrever
	- `X_OK`: se pode executar, ou entrar no caso de um diretório

- Devolve `0` quando **todas** as permissões pedidas estão liberadas
- Devolve `-1` quando alguma falta ou o arquivo não existe, com o motivo no `errno` (`ENOENT` quando não existe e `EACCES` quando falta permissão)
- Segue os links simbólicos, então confere o arquivo para onde o link aponta

```c
if (access("config.ini", F_OK) == 0) {
    // o arquivo existe
}

if (access("/usr/bin/gcc", X_OK) == 0) {
    // o gcc pode ser executado
}

if (access("dados.db", R_OK | W_OK) == 0) {
    // dá para ler e escrever
}
```

---

**Mostrando o motivo**

```c
#include <errno.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

int main(int argc, char *argv[])
{
    if (argc < 2) {
        fprintf(stderr, "uso: %s arquivo\n", argv[0]);
        return 1;
    }

    if (access(argv[1], R_OK) == -1) {
        printf("não dá para ler %s: %s\n", argv[1], strerror(errno));
        return 1;
    }

    printf("%s pode ser lido\n", argv[1]);
    return 0;
}
```

```text
não dá para ler /etc/sudoers: Permission denied
não dá para ler nada.txt: No such file or directory
notas.txt pode ser lido
```

---

**Conferir e depois abrir**

Conferir com `access` e só depois abrir deixa um intervalo entre as duas chamadas, e o arquivo pode ser apagado, trocado ou ter a permissão mudada nesse meio tempo:

```c
// frágil: o arquivo pode mudar entre o access e o open
if (access("dados.txt", R_OK) == 0) {
    int fd = open("dados.txt", O_RDONLY);
}

// melhor: tenta abrir direto e trata o erro
int fd = open("dados.txt", O_RDONLY);
if (fd == -1) {
    perror("dados.txt");
}
```

- Esse tipo de falha tem nome, *time of check to time of use*, e em programas que rodam com privilégios vira uma falha de segurança
- Quando o objetivo é usar o arquivo, abra e confira o retorno do `open`. Deixe o `access` para quando você só quer a informação, como mostrar um aviso ou escolher entre dois caminhos

> O `access` confere as permissões do usuário **real** do processo, e não do efetivo. Em um programa com setuid, que roda com as permissões de outro usuário, ele responde o que o usuário que chamou o programa pode fazer, e foi criado justamente para isso

> Sendo `root`, o `access` com `R_OK` e `W_OK` devolve `0` para quase qualquer arquivo. O `X_OK` só dá certo se o arquivo tiver pelo menos um bit de execução
