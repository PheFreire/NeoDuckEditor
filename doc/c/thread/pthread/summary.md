**Tutorial Prático: Contador Compartilhado com Mutex**

A baixo temos as funções da biblioteca `pthread` usadas para trabalhar com múltiplas threads em C: criar threads, esperar seu término, sincronizar acesso a dados compartilhados e coordenar threads entre si

> Programas que usam `pthread` precisam ser compilados com a flag `-pthread`, já que essas funções não fazem parte da biblioteca padrão do C, exigindo linkagem explícita com a biblioteca de threads. Como passar essa flag no gcc, no clang e no CMake está logo abaixo

---

**Compilando com gcc e clang**

A flag `-pthread` precisa estar tanto na compilação quanto no link. Ao compilar ela define a macro `_REENTRANT`, e ao linkar adiciona a biblioteca de threads

```bash
# gcc, compilando e linkando em um único comando
gcc programa.c -pthread -o programa

# clang, com a mesma flag do gcc
clang programa.c -pthread -o programa

# em duas etapas, a flag vai nas duas
clang -c programa.c -pthread -o programa.o
clang programa.o -pthread -o programa
```

- O clang aceita o `-pthread` com o mesmo efeito do gcc, então trocar um compilador pelo outro não muda o resto do comando
- Prefira `-pthread` a `-lpthread`. O `-lpthread` só adiciona a biblioteca no link e não define o `_REENTRANT` na compilação (ver `doc/c/compilers/gcc/cheatsheet/flags.md`)
- No macOS as funções de threads já fazem parte da `libSystem`, e o programa linka mesmo sem a flag. Mantenha o `-pthread` assim mesmo, para o mesmo comando funcionar nos sistemas em que a flag é obrigatória

---

**Compilando com CMake**

No `CMakeLists.txt` a flag não é escrita à mão. O módulo `Threads` descobre o que o compilador e o sistema precisam e entrega isso em um target importado, o `Threads::Threads`, que é ligado ao executável:

```cmake
cmake_minimum_required(VERSION 3.16)
project(contador C)

# se o sistema precisar de flag, usa -pthread em vez de -lpthread
set(THREADS_PREFER_PTHREAD_FLAG ON)

# procura a biblioteca de threads e cria o target Threads::Threads
find_package(Threads REQUIRED)

add_executable(programa programa.c)

# aplica no programa o que o sistema precisar para usar threads
target_link_libraries(programa PRIVATE Threads::Threads)
```

- O `Threads::Threads` só carrega o que o sistema realmente precisa. Se as funções de threads já estão na libc, como no macOS e no Linux com glibc 2.34 ou mais nova, ele fica vazio e não acrescenta flag nenhuma. Quando é preciso algo a mais, ele aplica na compilação e no link
- O `set(THREADS_PREFER_PTHREAD_FLAG ON)` faz o módulo escolher `-pthread` em vez de `-lpthread` nos sistemas que precisam de flag. Ele precisa vir antes do `find_package`, porque é no `find_package` que o módulo decide
- O `REQUIRED` faz o `cmake` parar com erro já na configuração se o sistema não tiver suporte a threads, em vez de falhar só no link
- O `PRIVATE` liga as threads só ao `programa`. Em uma biblioteca cujo header expõe tipos do `pthread`, como um `pthread_mutex_t` dentro de uma struct, use `PUBLIC` para quem usar a biblioteca também receber a flag
- O mesmo `CMakeLists.txt` funciona com o gcc e com o clang. O compilador é escolhido na configuração:

```bash
# configura usando o clang (sem -DCMAKE_C_COMPILER, o CMake usa o compilador padrão do sistema)
cmake -S . -B build -DCMAKE_C_COMPILER=clang

# compila e roda
cmake --build build
./build/programa
```

> Evite `target_link_libraries(programa PRIVATE -pthread)` e `-pthread` dentro do `CMAKE_C_FLAGS`. O primeiro coloca a flag só no link, e o segundo vale para todos os targets do projeto. O `Threads::Threads` aplica só no target que precisa, nas duas etapas, e se adapta a cada sistema, inclusive aos que não precisam de flag nenhuma (ver `doc/c/compilers/cmake/doc/dependencies.md`)

---

**Thread**

Uma thread é uma linha de execução dentro de um programa. Todo programa começa com uma única thread, a que roda o `main`, e pode criar outras para executar funções ao mesmo tempo que ela

> Um processo é o programa rodando, com a sua própria memória. As threads vivem dentro do processo e compartilham essa memória: as variáveis globais e tudo que foi alocado com `malloc` são vistos por todas elas. Cada thread só tem acesso a ver e modificar a própria pilha, ou seja, as variáveis locais da função que ela está executando

```text
programa
├── memória compartilhada  →  globais, heap (malloc)
├── thread main            →  pilha própria (variáveis locais do main)
├── thread 1               →  pilha própria (variáveis locais de incrementar)
└── thread 2               →  pilha própria (variáveis locais de incrementar)
```

- Compartilhar a memória é o que torna as threads úteis, porque elas trabalham sobre os mesmos dados simultaneamente sem precisar copiá-los

- É também o que as torna perigosas, ja que duas threads podem mexer no mesmo dado ao mesmo tempo

- A ordem em que as threads rodam é decidida pelo sistema operacional e muda a cada execução. Nunca conte com uma thread rodando antes da outra

**Veja na ordem**
- `doc/c/thread/pthread/functions/pthread_create.md`
- `doc/c/thread/pthread/functions/pthread_join.md`
- `doc/c/thread/pthread/functions/pthread_detach.md`
- `doc/c/thread/pthread/functions/pthread_self.md`
- `doc/c/thread/pthread/functions/pthread_exit.md`

---

**Condição de corrida e Mutex**

Uma condição de corrida acontece quando duas threads acessam o mesmo dado ao mesmo tempo, pelo menos uma delas escreve nele, e o resultado final depende de qual chegou primeiro

O `contador++` parece uma única operação, mas o processador executa três passos separados:

```c
int tmp = contador;  // 1. lê o valor da memória
tmp = tmp + 1;       // 2. soma 1
contador = tmp;      // 3. grava o valor de volta
```

Se duas threads fazem isso ao mesmo tempo, uma pode ler o valor antes da outra gravar, e um dos incrementos se perde:

```text
contador = 5
thread 1 lê 5
thread 2 lê 5
thread 1 grava 6
thread 2 grava 6   →  dois incrementos, mas o contador só subiu 1
```

O trecho de código que acessa o dado compartilhado e não pode ser executado por duas threads simultaneamente se chama seção crítica.

O erro de uma sessão crítica é imprevisível, não aparece sempre e quando aparece é de dificil diagnostico; Pois o programa pode executar seu fluxo corretamente em um teste e dar um valor errado no seguinte. Para contornar esta situação e permitir com que diferentes threads possam compartilhar um mesmo dado na memoria existe a estrutura Mutex.

O mutex funciona como um cruzamento estreito controlado por um semáforo, onde só passa um carro por vez. Nessa analogia os carros são as threads, o cruzamento é a seção crítica e o semáforo é o mutex. Enquanto um carro atravessa, o sinal fica vermelho para todos os outros, que param e esperam. Quando ele termina de passar o sinal abre de novo, mas os carros parados não formam uma fila organizada, então o primeiro que chegou não é necessariamente o próximo a passar. Quem escolhe qual thread acessa a seção critica quando o semáforo abre é o sistema operacional.

Na prática a thread trava o mutex antes de entrar na seção crítica e destrava ao sair

```c
pthread_mutex_lock(&mutex);    // trava. Se outra thread já travou, espera aqui até ela destravar
contador++;                    // seção crítica, só uma thread por vez passa por aqui
pthread_mutex_unlock(&mutex);  // destrava e libera uma das threads que estavam esperando
```

- O `pthread_mutex_lock` não falha quando o mutex está ocupado. Ele coloca a thread para esperar até o mutex ficar livre

- O mutex não sabe qual dado ele protege. É você que precisa travar o mesmo mutex em todo lugar que acessa aquele dado. Um acesso sem trava basta para a condição de corrida voltar

- Quem travou é quem destrava. Esquecer o `pthread_mutex_unlock` deixa todas as outras threads esperando para sempre (deadlock)

- Mantenha a seção crítica pequena. Enquanto uma thread segura o mutex, as outras ficam paradas, e o programa perde o ganho de rodar em paralelo

- Cada dado que poderá ser acessado por múltiplas threads deve possui uma Mutex associada a ele


**Veja na ordem**
- `doc/c/thread/pthread/functions/mutex/pthread_mutex_t.md`
- `doc/c/thread/pthread/functions/mutex/pthread_mutex_init.md`
- `doc/c/thread/pthread/functions/mutex/pthread_mutex_lock.md`
- `doc/c/thread/pthread/functions/mutex/pthread_mutex_unlock.md`
- `doc/c/thread/pthread/functions/mutex/pthread_mutex_destroy.md`

---

**Por que o mutex precisa ser iniciado**

O `pthread_mutex_t` é uma struct que guarda o estado da trava: se está travada, qual thread a segura e quais threads estão esperando. Declarar a variável só reserva o espaço na memória, e esse estado ainda não existe

- Uma variável local começa com lixo de memória. Usar um mutex nesse estado é comportamento indefinido, e o programa pode travar, deixar duas threads entrarem juntas ou funcionar por sorte

- O `pthread_mutex_init` preenche a struct com um estado válido de mutex destravado e aplica os atributos pedidos (`NULL` usa os atributos padrão)

- O mutex precisa ser iniciado antes de qualquer thread usá-lo, por isso o `pthread_mutex_init` vem antes do `pthread_create`

- Depois que todas as threads terminaram, o `pthread_mutex_destroy` libera o que o sistema reservou para o mutex. Ele só pode ser chamado com o mutex destravado e sem ninguém esperando por ele, por isso vem depois do `pthread_join`

Para um mutex global, existe a forma estática, que já declara a variável iniciada com os atributos padrão:

```c
pthread_mutex_t mutex = PTHREAD_MUTEX_INITIALIZER;  // dispensa o pthread_mutex_init
```

> O mutex resolve o acesso ao mesmo dado, mas não serve para uma thread esperar outra avisar que algo ficou pronto. Para isso existem as variáveis de condição (ver `../pthread_cond/summary.md`)

---

**Exemplo completo**

Exemplo mínimo e completo: várias threads incrementando um contador compartilhado, protegido por um mutex para evitar condições de corrida

```c
#include <stdio.h>
#include <pthread.h>

#define NUM_THREADS 4
#define INCREMENTOS 100000

int contador = 0;
pthread_mutex_t mutex;

void *incrementar(void *arg) {
    for (int i = 0; i < INCREMENTOS; i++) {
        pthread_mutex_lock(&mutex);
        contador++;
        pthread_mutex_unlock(&mutex);
    }
    return NULL;
}

int main() {
    pthread_t threads[NUM_THREADS];

    pthread_mutex_init(&mutex, NULL);

    for (int i = 0; i < NUM_THREADS; i++) {
        pthread_create(&threads[i], NULL, incrementar, NULL);
    }

    for (int i = 0; i < NUM_THREADS; i++) {
        pthread_join(threads[i], NULL);
    }

    pthread_mutex_destroy(&mutex);

    printf("contador final: %d\n", contador);
    return 0;
}
```

- **pthread_mutex_init** incia o mutex

- **pthread_create** dispara cada thread para rodar `incrementar` concorrentemente

- Cada thread usa **pthread_mutex_lock** e **pthread_mutex_unlock** para garantir que só uma delas consiga acessar a variavel `contador` por vez

- **pthread_join** espera todas as threads terminarem antes do `main` continuar

- **pthread_mutex_destroy** libera o mutex

