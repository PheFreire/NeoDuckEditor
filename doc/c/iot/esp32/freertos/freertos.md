**freertos**

> `freertos/FreeRTOS.h` — componente `freertos`

O FreeRTOS é o sistema operacional de tempo real que roda por baixo de todo firmware do ESP-IDF, dividindo a CPU entre várias tasks, colocando para esperar as que não têm nada a fazer e oferecendo filas, semáforos, mutex e event groups para as tasks trocarem dados e se sincronizarem sem condições de corrida

> Tempo real não quer dizer rápido, e sim previsível. O escalonador sempre roda a task de maior prioridade que está pronta, então uma task importante não espera uma menos importante terminar. É o que garante que um motor seja controlado no tempo certo mesmo com o Wi-Fi trabalhando

```c
#include "freertos/FreeRTOS.h"   // sempre o primeiro dos headers do FreeRTOS
#include "freertos/task.h"
#include "freertos/queue.h"
#include "freertos/semphr.h"
#include "freertos/event_groups.h"
```

- O `FreeRTOS.h` precisa vir antes dos outros headers do FreeRTOS. Incluir o `task.h` sozinho falha com `#error "include FreeRTOS.h must appear in source files before include task.h"`

---

**Conteúdo**

| Assunto | O que cobre | Ver |
|---------|-------------|-----|
| tasks | criar, apagar, prioridade, pilha, núcleos | `tasks.md` |
| delays e ticks | `vTaskDelay`, ticks, ritmo fixo | `delays-and-ticks.md` |
| filas | passar dados entre tasks e de ISR para task | `queues.md` |
| semáforos e mutex | proteger dados compartilhados, sinalizar eventos | `semaphores.md` |
| event groups | esperar uma combinação de condições | `event-groups.md` |
| notificações | o sinal mais leve de uma task ou ISR para outra task | `notifications.md` |
| uso em ISR | as funções `FromISR` e o `portYIELD_FROM_ISR` | `from-isr.md` |

- Cada função tem sua nota em `functions/`

---

**Estados de uma task**

```text
           xTaskCreate
               │
               ▼
┌──────────► pronta ◄──────────┐
│              │ escalonador   │ tempo acabou, dado chegou,
│              ▼ escolhe       │ semáforo liberado
│          rodando ────────────┤
│              │ vTaskDelay,   │
│              │ xQueueReceive │
│              ▼ sem dado      │
└─ outra    bloqueada ─────────┘
   de maior
   prioridade
   ficou pronta
```

- **rodando**: está usando um dos núcleos. No ESP32 até duas tasks rodam ao mesmo tempo, uma por núcleo

- **pronta**: quer rodar, esperando um núcleo livre

- **bloqueada**: esperando algo, sem gastar CPU nenhuma. É onde uma task bem escrita passa a maior parte do tempo

---

**Qual mecanismo usar**

| Preciso | Use |
|---------|-----|
| passar um valor de uma task ou ISR para outra task | fila |
| impedir duas tasks de mexer no mesmo dado ao mesmo tempo | mutex |
| avisar uma task específica que algo aconteceu | notificação |
| avisar qualquer task interessada que algo aconteceu | semáforo binário |
| esperar várias condições, como Wi-Fi conectado e sensor pronto | event group |

> Os conceitos de condição de corrida, seção crítica e mutex são os mesmos das threads POSIX, só que com as funções do FreeRTOS (ver `doc/c/thread/pthread/summary.md`)
