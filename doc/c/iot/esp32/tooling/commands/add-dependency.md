**idf.py add-dependency**

> ferramenta de linha de comando, vem com o ESP-IDF

O `idf.py add-dependency` adiciona um componente do registro de componentes da Espressif ao projeto, escrevendo o nome e a versão no `main/idf_component.yml`, e o próximo build baixa o componente para `managed_components` e compila ele junto com o resto

```bash
idf.py add-dependency "NAMESPACE/NOME^VERSAO"
```

- `NAMESPACE/NOME`: o nome do componente no registro, como aparece na página dele

- `^VERSAO`: aceita qualquer versão compatível a partir dessa, no mesmo formato de versionamento semântico

---

```bash
idf.py add-dependency "espressif/led_strip^2.5.0"
```

```yaml
# main/idf_component.yml gerado
dependencies:
  espressif/led_strip: "^2.5.0"
  idf:
    version: ">=5.0"
```

- O build seguinte resolve as versões, baixa para `managed_components/` e grava as versões exatas no `dependencies.lock`

- Versione o `idf_component.yml` e o `dependencies.lock`. A pasta `managed_components/` é gerada e não vai para o git

- O componente fica disponível para o `main` sem `REQUIRES`, como os do ESP-IDF

> Um componente externo é código de terceiros rodando no firmware. Confira a versão do ESP-IDF que ele suporta, escrita na página do registro, antes de adicionar
