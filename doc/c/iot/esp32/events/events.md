**events**

> `esp_event.h` — componente `esp_event`

O loop de eventos do ESP-IDF é um mecanismo de publicação e assinatura, onde componentes como o Wi-Fi publicam eventos, como conectou, desconectou ou recebeu IP, e o programa registra funções handler que são chamadas quando um evento de interesse acontece, sem precisar ficar perguntando o estado o tempo todo

```c
#include "esp_event.h"
#include "esp_wifi.h"

static void ao_evento(void *arg, esp_event_base_t base, int32_t id, void *dados)
{
    if (base == WIFI_EVENT && id == WIFI_EVENT_STA_DISCONNECTED) {
        ESP_LOGW(TAG, "Wi-Fi caiu");
    }
}

void app_main(void)
{
    ESP_ERROR_CHECK(esp_event_loop_create_default());
    ESP_ERROR_CHECK(esp_event_handler_instance_register(WIFI_EVENT, ESP_EVENT_ANY_ID,
                                                        ao_evento, NULL, NULL));
}
```

---

**Base e id**

Cada evento é identificado por dois valores:

| Parte | Tipo | O que é | Exemplo |
|-------|------|---------|---------|
| base | `esp_event_base_t`, uma string | a família, quem publica | `WIFI_EVENT`, `IP_EVENT` |
| id | `int32_t` | qual evento da família | `WIFI_EVENT_STA_START`, `IP_EVENT_STA_GOT_IP` |

- Um handler pode ser registrado para um id específico, ou para todos os ids de uma base com `ESP_EVENT_ANY_ID`

- O `base` é comparado com `==` porque cada base é um ponteiro único para uma string constante

---

**O handler**

```c
void handler(void *arg, esp_event_base_t base, int32_t id, void *dados);
```

- `arg`: o ponteiro passado no registro

- `base` e `id`: qual evento chegou

- `dados`: dados do evento, com tipo diferente para cada um. No `IP_EVENT_STA_GOT_IP` é um `ip_event_got_ip_t *`

- Roda na task do loop de eventos padrão, chamada `sys_evt`. Um handler lento atrasa todos os eventos seguintes, inclusive os do Wi-Fi

- Os `dados` só valem durante a chamada. Para usar depois, copie

---

**Eventos do próprio programa**

O programa também pode criar uma base e publicar eventos próprios, para separar quem detecta algo de quem reage:

```c
// em um header compartilhado
ESP_EVENT_DECLARE_BASE(SENSOR_EVENT);
enum { SENSOR_EVENT_ALARME, SENSOR_EVENT_NORMAL };

// em um .c
ESP_EVENT_DEFINE_BASE(SENSOR_EVENT);

// quem detecta publica
float temp = 45.2f;
esp_event_post(SENSOR_EVENT, SENSOR_EVENT_ALARME, &temp, sizeof(temp), portMAX_DELAY);

// quem reage se registra
static void ao_alarme(void *arg, esp_event_base_t base, int32_t id, void *dados)
{
    float temp = *(float *)dados;
    ESP_LOGW(TAG, "alarme: %.1f graus", temp);
}
esp_event_handler_instance_register(SENSOR_EVENT, SENSOR_EVENT_ALARME, ao_alarme, NULL, NULL);
```

| Função | O que faz | Ver |
|--------|-----------|-----|
| `esp_event_loop_create_default` | cria o loop de eventos padrão | `functions/esp_event_loop_create_default.md` |
| `esp_event_handler_instance_register` | registra um handler | `functions/esp_event_handler_instance_register.md` |
| `esp_event_handler_instance_unregister` | remove um handler | `functions/esp_event_handler_instance_unregister.md` |
| `esp_event_post` | publica um evento | `functions/esp_event_post.md` |
