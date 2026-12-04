**esp_netif_create_default_wifi_sta**

> `esp_netif.h`, `esp_wifi_default.h` — componentes `esp_netif`, `esp_wifi`

O `esp_netif_create_default_wifi_sta` cria a interface de rede da estação Wi-Fi com a configuração padrão, ligando o driver do Wi-Fi à pilha TCP/IP e ligando o cliente DHCP que vai pedir um IP ao roteador

```c
#include "esp_netif.h"
#include "esp_wifi.h"

esp_netif_t *esp_netif_create_default_wifi_sta(void);
```

---

> Devolve o ponteiro para a interface criada

> Aborta o programa se faltar memória ou se o `esp_netif_init` e o `esp_event_loop_create_default` não tiverem sido chamados antes

> Registra sozinho os handlers internos que ligam os eventos do Wi-Fi à pilha TCP/IP

---

```c
esp_netif_t *sta = esp_netif_create_default_wifi_sta();

// nome que aparece na lista de dispositivos do roteador
esp_netif_set_hostname(sta, "estufa-01");
```

---

**IP fixo**

Com o handle da interface, é possível desligar o DHCP e usar um IP fixo:

```c
esp_netif_dhcpc_stop(sta);

esp_netif_ip_info_t ip = { 0 };
esp_netif_str_to_ip4("192.168.0.50", &ip.ip);
esp_netif_str_to_ip4("192.168.0.1", &ip.gw);
esp_netif_str_to_ip4("255.255.255.0", &ip.netmask);
esp_netif_set_ip_info(sta, &ip);
```

> Para o modo ponto de acesso, a função equivalente é o `esp_netif_create_default_wifi_ap`
