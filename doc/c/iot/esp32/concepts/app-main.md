**app_main**

> função do programa chamada pelo ESP-IDF, não precisa de header

O `app_main` é a função que o ESP-IDF chama quando termina de iniciar o chip, fazendo o papel do `main` de um programa comum, mas rodando dentro de uma task do FreeRTOS chamada `main`, ao lado de outras tasks do sistema que já estão funcionando

```c
void app_main(void)
{
    // configura periféricos, cria tasks, inicia o Wi-Fi
}
```

- Não recebe argumentos e não devolve nada. Não existe linha de comando nem código de saída em um microcontrolador

- Roda na task `main`, no núcleo `0`, com prioridade `1` e pilha de `3584` bytes. A pilha muda em `menuconfig`, na opção `Main task stack size`

- O `stdio` já está pronto quando ele começa, então `printf` funciona e aparece no monitor

> Por ser chamada a partir de código do ESP-IDF, a função precisa se chamar exatamente `app_main` e não pode ser `static`

---

**Quando o app_main termina**

Diferente do `main`, terminar o `app_main` não encerra o programa. Só a task `main` é apagada, e as outras continuam:

```c
void app_main(void)
{
    xTaskCreate(tarefa_sensor, "sensor", 4096, NULL, 5, NULL);
    xTaskCreate(tarefa_display, "display", 4096, NULL, 4, NULL);
    // termina aqui, sensor e display continuam rodando
}
```

```text
I (300) main_task: Calling app_main()
I (310) main_task: Returned from app_main()
```

- Tudo que precisa continuar existindo depois do `app_main` precisa estar em variáveis `static`, globais ou na heap. As variáveis locais do `app_main` deixam de existir quando ele termina

- Passar o endereço de uma variável local do `app_main` para uma task é um erro clássico, porque a task vai ler uma pilha que já foi liberada

---

**Loop no app_main**

Também é possível fazer o trabalho todo dentro do próprio `app_main`, com um loop que nunca termina:

```c
void app_main(void)
{
    configurar();

    while (1) {
        ler_sensor();
        vTaskDelay(pdMS_TO_TICKS(1000));  // obrigatório, libera a CPU
    }
}
```

> Um `while (1)` sem nenhum `vTaskDelay` ou outra espera ocupa a CPU o tempo todo, impede a task de ociosidade de rodar e dispara o watchdog depois de alguns segundos (ver `common-mistakes.md`)
