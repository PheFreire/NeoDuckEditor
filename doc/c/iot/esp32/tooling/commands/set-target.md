**idf.py set-target**

> ferramenta de linha de comando, vem com o ESP-IDF

O `idf.py set-target` escolhe para qual chip o projeto é compilado, apagando o `build` e o `sdkconfig` atuais e gerando um novo `sdkconfig` com os valores padrão daquele chip

```bash
idf.py set-target CHIP
```

- `CHIP`: `esp32`, `esp32s2`, `esp32s3`, `esp32c3`, `esp32c6` e os outros suportados pela versão instalada

---

```bash
idf.py set-target esp32
```

```text
Adding "set-target"'s dependency "fullclean" to list of commands with default set of options.
...
-- Building ESP-IDF components for target esp32
```

- Precisa ser rodado uma vez por projeto, antes do primeiro `build`. Sem ele o projeto é compilado para `esp32` por padrão

- Apaga o `sdkconfig`. As opções escolhidas no `menuconfig` se perdem, exceto as que estão no `sdkconfig.defaults` (ver `../../concepts/sdkconfig.md`)

- O chip escolhido fica no `sdkconfig` como `CONFIG_IDF_TARGET="esp32"`

> Gravar um firmware de um chip em outro falha no `flash` com `This chip is ESP32, not ESP32-S3. Wrong chip argument?`. Confira o chip escrito no módulo da placa
