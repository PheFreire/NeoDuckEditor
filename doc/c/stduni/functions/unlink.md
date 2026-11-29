**unlink**

> `unistd.h`

O `unlink` apaga um nome de arquivo do diretório, e quando esse era o último nome e nenhum processo está com o arquivo aberto, o sistema libera o espaço que ele ocupava no disco

> No disco, o conteúdo de um arquivo e o nome dele são coisas separadas. O diretório só guarda o nome e aponta para o conteúdo, e um mesmo conteúdo pode ter vários nomes (os *hard links*, criados com `link` ou `ln`). O `unlink` remove um desses nomes, e o conteúdo só some quando não sobra nenhum nome e nenhum `fd` aberto

```c
#include <unistd.h>

int unlink(const char *path);
```

- `path`: o caminho do arquivo a ser apagado

- Devolve `0` em caso de sucesso e `-1` em caso de erro, com o motivo no `errno`
- Não apaga diretórios. Para um diretório vazio use o `rmdir`, também da `unistd.h`
- Em um link simbólico, apaga o próprio link e não o arquivo para onde ele aponta
- Precisa de permissão de escrita no **diretório** onde o arquivo está, e não no arquivo

```c
if (unlink("cache.tmp") == -1) {
    perror("unlink");  // unlink: No such file or directory
}
```

---

**Erros comuns**

| `errno` | Quando acontece |
|---------|-----------------|
| `ENOENT` | o arquivo não existe |
| `EACCES` | sem permissão de escrita no diretório |
| `EISDIR` | o caminho é um diretório no Linux (no macOS o erro é `EPERM`) |
| `EBUSY` | o arquivo está em uso pelo sistema, como um ponto de montagem |

---

**Arquivo temporário que se apaga sozinho**

Como o conteúdo continua existindo enquanto houver um `fd` aberto, dá para apagar o nome logo depois de abrir. O programa continua usando o arquivo, e ele some do disco quando o `fd` é fechado ou o programa termina, mesmo que termine com um erro:

```c
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

int main(void)
{
    char nome[] = "/tmp/trabalhoXXXXXX";  // o mkstemp troca os X por um nome livre

    int fd = mkstemp(nome);
    if (fd == -1) {
        perror("mkstemp");
        return 1;
    }

    unlink(nome);  // some da pasta, mas continua aberto no fd

    write(fd, "rascunho", 8);
    lseek(fd, 0, SEEK_SET);

    char buf[8];
    read(fd, buf, sizeof(buf));
    printf("%.*s\n", (int)sizeof(buf), buf);

    close(fd);  // aqui o espaço no disco é liberado
    return 0;
}
```

```text
rascunho
```

> Enquanto o arquivo apagado está aberto, ele continua ocupando espaço mesmo sem aparecer no `ls`. É por isso que apagar um log grande de um programa que ainda está rodando não libera o disco até o programa fechar o arquivo

> O `remove`, da `stdio.h`, faz parte do padrão C e funciona também no Windows. Em sistemas POSIX ele chama o `unlink` para arquivos e o `rmdir` para diretórios
