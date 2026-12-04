**wifi**

> `esp_wifi.h`, `esp_netif.h` — componentes `esp_wifi`, `esp_netif`

O Wi-Fi do ESP32 conecta o chip a uma rede sem fio de 2.4 GHz como estação, igual a um celular ou notebook, ou cria a própria rede como ponto de acesso, e funciona junto com a pilha TCP/IP do `esp_netif` e com o loop de eventos, que avisa o programa a cada mudança de estado da conexão

---

**Conteúdo**

| Assunto | O que cobre | Ver |
|---------|-------------|-----|
| fluxo da conexão | a ordem das chamadas e dos eventos | `connection-flow.md` |
| modo estação | conectar em uma rede, reconectar, esperar o IP | `station.md` |

- Cada função tem sua nota em `functions/`

---

**Camadas**

```text
seu código         →  esp_wifi_set_config, esp_wifi_connect, eventos
esp_wifi           →  o driver do rádio, autenticação, WPA2
esp_netif          →  liga o Wi-Fi à pilha TCP/IP, DHCP, DNS
lwIP               →  a pilha TCP/IP, usada por sockets e HTTP
```

- O `esp_wifi` cuida do rádio e da associação com o roteador

- O `esp_netif` cuida do endereço IP. Estar associado ao roteador não é o mesmo que ter IP. O programa só pode usar a rede depois do `IP_EVENT_STA_GOT_IP`

---

**Modos**

| Modo | O ESP32 é | Uso |
|------|-----------|-----|
| `WIFI_MODE_STA` | estação, conecta em um roteador | quase todos os projetos |
| `WIFI_MODE_AP` | ponto de acesso, cria a rede | configurar o dispositivo pelo celular |
| `WIFI_MODE_APSTA` | os dois ao mesmo tempo | configuração enquanto continua conectado |

---

**Funções**

| Função | O que faz | Ver |
|--------|-----------|-----|
| `esp_netif_init` | inicia a pilha TCP/IP | `functions/esp_netif_init.md` |
| `esp_netif_create_default_wifi_sta` | cria a interface de rede da estação | `functions/esp_netif_create_default_wifi_sta.md` |
| `esp_wifi_init` | inicia o driver do Wi-Fi | `functions/esp_wifi_init.md` |
| `esp_wifi_set_mode` | escolhe estação, AP ou os dois | `functions/esp_wifi_set_mode.md` |
| `esp_wifi_set_config` | nome e senha da rede | `functions/esp_wifi_set_config.md` |
| `esp_wifi_start` | liga o rádio | `functions/esp_wifi_start.md` |
| `esp_wifi_connect` | conecta na rede configurada | `functions/esp_wifi_connect.md` |
| `esp_wifi_disconnect` | desconecta da rede | `functions/esp_wifi_disconnect.md` |
| `esp_wifi_stop` | desliga o rádio | `functions/esp_wifi_stop.md` |

---

**Limitações**

- Só 2.4 GHz. Redes de 5 GHz não aparecem para o ESP32

- WPA2 e WPA3 pessoal funcionam direto. Redes corporativas (WPA2 Enterprise) precisam de configuração extra

- Redes com portal de login, como de hotéis e aeroportos, não funcionam sem implementar o login

- O Wi-Fi ligado consome de 100 a 260 mA, e picos de corrente podem causar brownout com cabos ou fontes fracas (ver `../concepts/common-mistakes.md`)

> O Wi-Fi depende da NVS e do loop de eventos padrão. A ordem `nvs_flash_init`, `esp_netif_init`, `esp_event_loop_create_default` antes do `esp_wifi_init` é obrigatória (ver `connection-flow.md`)
