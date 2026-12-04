**Atenuação**

> `esp_adc/adc_oneshot.h` — componente `esp_adc`

A atenuação é um divisor de tensão dentro do ADC que reduz o sinal antes da medição, escolhida por canal, e define qual faixa de tensão o ADC consegue medir, trocando faixa maior por precisão menor

---

| Atenuação | Faixa medida com calibração no ESP32 |
|-----------|--------------------------------------|
| `ADC_ATTEN_DB_0` | de 100 mV a 950 mV |
| `ADC_ATTEN_DB_2_5` | de 100 mV a 1250 mV |
| `ADC_ATTEN_DB_6` | de 150 mV a 1750 mV |
| `ADC_ATTEN_DB_12` | de 150 mV a 2450 mV |

- Sem calibração, o `ADC_ATTEN_DB_12` lê até cerca de `3.1 V`, mas acima de `2.45 V` a precisão piora

- Para um sinal que vai de `0` a `3.3 V`, como um potenciômetro ligado no `3.3 V`, use `ADC_ATTEN_DB_12`

- Para sinais pequenos, como um sensor que vai até `0.8 V`, use `ADC_ATTEN_DB_0`, que tem mais resolução nessa faixa

```c
adc_oneshot_chan_cfg_t cfg = {
    .atten = ADC_ATTEN_DB_12,
    .bitwidth = ADC_BITWIDTH_DEFAULT,
};
```

---

**Sinais maiores que 3.3 V**

O pino nunca pode receber mais que `3.3 V`. Para medir uma bateria de `4.2 V` ou um sinal de `5 V`, use um divisor resistivo:

```text
bateria (até 4.2 V)
   │
 100 kohms
   │
   ├──── GPIO 34   →  recebe até 2.1 V
   │
 100 kohms
   │
  GND
```

```c
int mv;
adc_cali_raw_to_voltage(cali, bruto, &mv);
int bateria_mv = mv * 2;   // o divisor dividiu por 2
```

> A constante `ADC_ATTEN_DB_11` de versões anteriores é a mesma coisa que `ADC_ATTEN_DB_12`. Ela foi renomeada no ESP-IDF 5.2 porque o valor real é 12 dB
