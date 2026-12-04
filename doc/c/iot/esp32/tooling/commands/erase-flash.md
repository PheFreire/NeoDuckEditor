**idf.py erase-flash**

> ferramenta de linha de comando, vem com o ESP-IDF

O `idf.py erase-flash` apaga a flash inteira da placa, incluindo o firmware, a tabela de partições e todos os dados guardados na NVS, deixando o chip como saiu da fábrica até a próxima gravação

```bash
idf.py -p PORTA erase-flash
```

---

```bash
idf.py -p /dev/cu.usbserial-0001 erase-flash flash monitor
```

- Depois do `erase-flash` a placa não tem firmware nenhum, e só volta a funcionar depois de um `flash`

- Apaga as credenciais do Wi-Fi e qualquer valor que o programa tenha guardado com `nvs_set_...`

---

**Quando usar**

- Para testar o firmware como se a placa fosse nova, sem valores antigos na NVS

- Quando o `nvs_flash_init` devolve `ESP_ERR_NVS_NO_FREE_PAGES` ou `ESP_ERR_NVS_NEW_VERSION_FOUND` e você quer limpar à mão (ver `../../nvs/functions/nvs_flash_init.md`)

- Depois de mudar a tabela de partições, para não deixar dados antigos em lugares que agora são de outra partição

```bash
idf.py -p PORTA erase-otadata   # apaga só a escolha da partição OTA ativa
```

> Uma flash de 4 MB demora alguns segundos para apagar. Durante esse tempo nada aparece no terminal além de `Erasing flash (this may take a while)...`
