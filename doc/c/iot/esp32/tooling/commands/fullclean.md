**idf.py fullclean**

> ferramenta de linha de comando, vem com o ESP-IDF

O `idf.py fullclean` apaga a pasta `build` inteira, fazendo o próximo `build` configurar e compilar tudo do zero, o que resolve problemas de cache depois de trocar a versão do ESP-IDF, mudar o `sdkconfig.defaults` ou mover o projeto de lugar

```bash
idf.py fullclean
```

- Não apaga o `sdkconfig`. Para voltar as opções ao padrão, apague o `sdkconfig` à mão

- O próximo build demora como o primeiro, porque todos os componentes são recompilados

---

**Quando usar**

- Depois de atualizar o ESP-IDF

- Depois de mover ou renomear a pasta do projeto, já que o `build` guarda caminhos absolutos

- Quando o build falha com erros que não fazem sentido com o código atual

```bash
idf.py clean        # mais leve, apaga só os objetos compilados e mantém a configuração do CMake
```

> O `fullclean` só apaga a pasta se ela tiver sido criada pelo `idf.py`. Uma pasta `build` criada por outra ferramenta faz ele recusar com uma mensagem, para não apagar algo que não é dele
