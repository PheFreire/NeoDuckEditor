**close**

> `unistd.h`

O `close` fecha um descritor de arquivo, devolvendo o número para o sistema e liberando o que estava ligado a ele, seja um arquivo, um pipe ou um socket

```c
#include <unistd.h>

int close(int fd);
```

- `fd`: o descritor a ser fechado

- Devolve `0` em caso de sucesso e `-1` em caso de erro, com o motivo no `errno`
- Depois do `close` o número fica livre, e o próximo `open`, `pipe` ou `socket` recebe sempre o **menor** número livre, então pode receber esse mesmo
- O recurso só é liberado de verdade quando o último descritor que aponta para ele é fechado. Depois de um `fork` ou de um `dup`, cada cópia precisa do seu próprio `close`
- Um arquivo que já foi apagado com `unlink` só some do disco quando o último `fd` aberto nele é fechado (ver `unlink.md`)

```c
int fd = open("log.txt", O_WRONLY | O_CREAT, 0644);
write(fd, "ok\n", 3);
close(fd);  // a partir daqui o fd não vale mais
```

---

**Fechar duas vezes**

Chamar `close` de novo no mesmo número é perigoso, porque o número pode já ter sido reaproveitado por outra abertura:

```c
close(fd);                                // fd era 3
int outro = open("dados.bin", O_RDONLY);  // recebe o 3 de novo
close(fd);                                // fecha o dados.bin sem querer
```

- Em um programa com threads o problema é pior, já que a outra abertura pode ter acontecido em outra thread no meio das duas chamadas
- Depois de fechar, coloque `-1` na variável e só chame `close` se ela for diferente de `-1`

---

**O close também pode falhar**

Em alguns sistemas de arquivos, como os de rede, o erro de uma escrita só aparece no `close`. Em um programa que precisa garantir que os dados foram salvos, confira o retorno:

```c
if (close(fd) == -1) {
    perror("close");  // os dados podem não ter sido gravados
}
```

- Mesmo quando devolve `-1`, o descritor já foi fechado. Não chame `close` de novo para tentar outra vez, nem com `EINTR`
- Para garantir que os dados chegaram ao disco, e não só ao cache do sistema, chame o `fsync(fd)` antes do `close`

> Em pipes, o lado de leitura só recebe o fim (`read` devolvendo `0`) quando **todos** os descritores do lado de escrita foram fechados, inclusive as cópias que ficaram no processo pai ou filho depois do `fork`. Esquecer um `close` deixa o leitor esperando para sempre (ver `pipe.md`)

> Os descritores que ainda estiverem abertos são fechados sozinhos quando o processo termina, mas não conte com isso em programas que rodam por muito tempo. O número de `fd` abertos ao mesmo tempo tem um limite, e esquecer de fechar acaba em `EMFILE` (ver `sysconf.md`)

> Sobre um socket TCP, o `close` também começa o encerramento da conexão (ver `doc/c/socket/functions/unistd/close.md`)
