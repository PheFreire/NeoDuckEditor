**Fade**

> `driver/ledc.h` — componente `esp_driver_ledc`

O fade do LEDC muda o duty de um canal gradualmente até um valor final em um tempo escolhido, com o próprio hardware fazendo cada passo, o que gera transições suaves de brilho sem nenhuma task precisar atualizar o duty em loop

---

```text
ledc_fade_func_install(0)                         →  uma vez, prepara o fade
ledc_set_fade_with_time(modo, canal, alvo, ms)    →  define até onde e em quanto tempo
ledc_fade_start(modo, canal, LEDC_FADE_NO_WAIT)   →  começa, sem esperar terminar
```

```c
ESP_ERROR_CHECK(ledc_fade_func_install(0));

while (1) {
    // acende em 1 segundo
    ledc_set_fade_with_time(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, 8191, 1000);
    ledc_fade_start(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, LEDC_FADE_WAIT_DONE);

    // apaga em 1 segundo
    ledc_set_fade_with_time(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, 0, 1000);
    ledc_fade_start(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_0, LEDC_FADE_WAIT_DONE);
}
```

- Com `LEDC_FADE_WAIT_DONE`, a task fica bloqueada até o fade terminar, sem gastar CPU

- Com `LEDC_FADE_NO_WAIT`, a função volta na hora e o fade continua no hardware

> Durante um fade, não chame `ledc_set_duty` no mesmo canal. Espere o fade terminar ou comece outro fade, que substitui o anterior
