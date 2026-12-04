**nvs_close**

> `nvs.h` — componente `nvs_flash`

O `nvs_close` fecha um handle de namespace aberto com `nvs_open`, liberando a memória do handle

```c
#include "nvs.h"

void nvs_close(nvs_handle_t handle);
```

- `handle`: o handle a fechar

---

> Não devolve nada

> Não grava nada. Escritas sem `nvs_commit` antes do `nvs_close` podem não estar na flash

---

```c
nvs_set_str(nvs, "nome", "estufa");
nvs_commit(nvs);   // primeiro confirma
nvs_close(nvs);    // depois fecha
```

> Um handle pode ficar aberto durante todo o programa, para não abrir e fechar a cada acesso. Feche só quando não for mais usar
