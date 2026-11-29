**unistd.h**

> `unistd.h`

A `unistd.h` é o header do POSIX com as funções que conversam direto com o sistema operacional: ler e escrever em descritores de arquivo, criar processos e trocar o programa que eles rodam, ligar processos com pipes, dormir, mudar de diretório e consultar limites do sistema

> O nome vem de *UNIX standard*. Ela não faz parte do padrão C, e sim do POSIX, o padrão que define o que um sistema do tipo UNIX precisa oferecer. Por isso funciona no Linux e no macOS, mas não existe no Windows sem uma camada de compatibilidade

```c
#include <unistd.h>
```

- Não precisa de nenhuma flag de compilação extra, as funções já estão na libc do sistema
- Com `-std=c11` no Linux, as funções principais continuam disponíveis, mas algumas ficam escondidas, como o `getopt` e o `usleep`. Defina `_POSIX_C_SOURCE 200809L` antes de qualquer `#include` ou compile com `-std=gnu11`

```c
#define _POSIX_C_SOURCE 200809L  // libera tudo do POSIX 2008 com -std=c11

#include <unistd.h>
```

---

**Descritores de arquivo**

Quase todas as funções da `unistd.h` trabalham com descritores de arquivo (`fd`), números inteiros que o sistema entrega quando algo é aberto. Arquivos, pipes, sockets e o terminal são todos tratados do mesmo jeito, por um `fd`

| Número | Constante | O que é |
|--------|-----------|---------|
| `0` | `STDIN_FILENO` | entrada padrão, o teclado ou o que vier por `<` e `\|` |
| `1` | `STDOUT_FILENO` | saída padrão, a tela ou o que for redirecionado com `>` |
| `2` | `STDERR_FILENO` | saída de erro, a tela mesmo quando a saída padrão foi redirecionada |

- Um novo `fd` recebe sempre o menor número livre, então o primeiro arquivo aberto por um programa costuma ser o `3`
- O `FILE *` da `stdio.h` é montado em cima de um `fd`, com um buffer na frente. O `fileno(stdout)` devolve o `fd` por trás dele, que é o `1`
- As funções da `unistd.h` não têm buffer. Cada `read` e cada `write` é uma chamada ao sistema

---

**Erros e errno**

Quase todas as funções seguem o mesmo padrão para avisar que algo deu errado:

- Devolvem `-1` (ou `NULL`, nas que devolvem ponteiro) e guardam o motivo no `errno`, da `errno.h`
- O `errno` só vale logo depois de uma chamada que falhou. Uma chamada que dá certo não zera ele
- O `perror("contexto")` mostra o contexto seguido da mensagem do `errno` no `stderr`, e o `strerror(errno)` devolve a mesma mensagem como string

```c
if (chdir("/nao/existe") == -1) {
    perror("chdir");  // chdir: No such file or directory
}
```

> O `EINTR` aparece em várias funções que bloqueiam, como `read`, `write` e `waitpid`. Ele indica que um sinal com handler chegou durante a espera, e na maioria das vezes o certo é só chamar a função de novo

---

**Funções**

| Função | O que faz | Ver |
|--------|-----------|-----|
| `sleep` | pausa a thread por alguns segundos | `functions/sleep.md` |
| `alarm` | agenda um `SIGALRM` para daqui a alguns segundos | `functions/alarm.md` |
| `read` | lê bytes de um `fd` | `functions/read.md` |
| `write` | escreve bytes em um `fd` | `functions/write.md` |
| `close` | fecha um `fd` | `functions/close.md` |
| `lseek` | muda a posição de leitura e escrita de um `fd` | `functions/lseek.md` |
| `dup`, `dup2` | copia um `fd`, usado para redirecionar a entrada e a saída | `functions/dup.md` |
| `pipe` | cria um canal entre dois `fd` | `functions/pipe.md` |
| `fork` | cria um processo filho, cópia do atual | `functions/fork.md` |
| `execl`, `execvp`... | troca o programa que o processo roda | `functions/exec.md` |
| `_exit` | encerra o processo sem as limpezas do `exit` | `functions/_exit.md` |
| `getpid`, `getppid` | devolve o PID do processo e do pai | `functions/getpid.md` |
| `access` | confere se um arquivo existe e as permissões | `functions/access.md` |
| `unlink` | apaga um nome de arquivo | `functions/unlink.md` |
| `getcwd` | devolve o diretório de trabalho atual | `functions/getcwd.md` |
| `chdir` | muda o diretório de trabalho | `functions/chdir.md` |
| `isatty` | diz se um `fd` é um terminal | `functions/isatty.md` |
| `sysconf` | consulta limites do sistema, como o número de processadores | `functions/sysconf.md` |
| `getopt` | lê as opções de linha de comando | `functions/getopt.md` |

---

**Como os processos são criados**

O shell, ao rodar `ls -l > saida.txt`, usa quase toda a `unistd.h` em sequência:

```text
shell
├── fork        →  cria um filho, cópia do shell
│   ├── open + dup2  →  o STDOUT_FILENO do filho passa a ser o saida.txt
│   ├── close        →  fecha o fd que sobrou do open
│   └── execvp       →  o filho deixa de ser o shell e vira o ls
└── waitpid     →  o shell espera o ls terminar e lê o código de saída
```

- O `fork` separa o processo novo, e o `exec` troca o programa só dele, deixando o shell intacto
- Tudo que o filho muda entre o `fork` e o `exec`, como os descritores e o diretório, continua valendo para o novo programa
- O `waitpid` vem da `sys/wait.h`, e não da `unistd.h`, mas sempre aparece junto com o `fork`

**Veja na ordem**
- `doc/c/stduni/functions/read.md`
- `doc/c/stduni/functions/write.md`
- `doc/c/stduni/functions/close.md`
- `doc/c/stduni/functions/lseek.md`
- `doc/c/stduni/functions/dup.md`
- `doc/c/stduni/functions/fork.md`
- `doc/c/stduni/functions/exec.md`
- `doc/c/stduni/functions/_exit.md`
- `doc/c/stduni/functions/pipe.md`
- `doc/c/stduni/functions/getpid.md`

---

**Outras funções do diretório**

Docs deste diretório que não dependem da ordem acima:

- `functions/sleep.md`: pausar o programa e o que acontece quando um sinal chega no meio
- `functions/alarm.md`: limite de tempo para uma tarefa ou para esperar a entrada
- `functions/access.md`: conferir se um arquivo existe e se pode ser lido, escrito ou executado
- `functions/unlink.md`: apagar arquivos e o truque do arquivo temporário
- `functions/getcwd.md`: descobrir o diretório atual
- `functions/chdir.md`: mudar de diretório e por que o `cd` é do próprio shell
- `functions/isatty.md`: diferenciar o terminal de um arquivo ou pipe
- `functions/sysconf.md`: número de processadores, tamanho da página e outros limites
- `functions/getopt.md`: opções de linha de comando como `-v` e `-n 3`

> Várias funções da `unistd.h` já aparecem em outras notas com foco em um assunto específico. O uso de `read`, `write` e `close` em sockets está em `doc/c/socket/functions/unistd/`, e o `sleep` junto com o `nanosleep` está em `doc/c/time/sleep/`

> As funções da `stdio.h`, como `printf` e `fread`, são mais práticas para texto e arquivos comuns porque têm buffer e formatação. Use as da `unistd.h` quando precisar controlar o `fd` em si: pipes, redirecionamentos, processos filhos, ou quando o buffer da `stdio.h` atrapalha
