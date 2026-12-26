# Tasas de cambio

Cómo se guardan, se descargan y se usan las tasas. El código está en
`ExchangeRateTable` (convertir), `ExchangeRateService` (leer y guardar) y
`RateRefreshService` (descargar).

---

## Requirements

### Requirement: Todas las tasas se guardan contra el dólar

Cada fila de `exchangeRates` MUST decir cuántos dólares (USD) vale una unidad
de su moneda, sea cual sea la moneda preferida del usuario. NO MUST existir
filas de la propia moneda USD.

La tasa entre dos monedas cualesquiera es la división de sus dos filas. Por
eso cambiar la moneda preferida, el modo de moneda o la fuente NO MUST tocar
las filas guardadas.

Las pantallas muestran y piden las tasas contra la moneda preferida ("1 X = N
preferida"). La conversión MUST hacerse solo en `ExchangeRateService`.

#### Scenario: Cambiar de moneda preferida

- GIVEN las filas `VES = 0,0025` (400 Bs. por dólar) y `EUR = 1,15`
- WHEN el usuario cambia la moneda preferida de USD a VES
- THEN ninguna fila cambia
- AND 1 USD se muestra como 400 Bs. y 1 EUR como 460 Bs.

#### Scenario: Tasa manual con otra moneda preferida

- GIVEN la moneda preferida es VES y 1 USD = 400 Bs.
- WHEN el usuario escribe "1 COP = 0,1 Bs."
- THEN se guarda `COP = 0,00025`

#### Scenario: Tasa manual sin saber cuánto vale la preferida

- GIVEN la moneda preferida es EUR y no hay ninguna tasa del euro
- WHEN el usuario intenta guardar la tasa de otra moneda
- THEN MUST pedirle antes la del dólar, y no guardar nada

---

### Requirement: Fuentes

`exchangeRates.source` MUST ser uno de estos valores en minúsculas:

| Valor | Significado |
|-------|-------------|
| `'bcv'` | Mercado oficial de Venezuela (bolívar y euro), de DolarApi |
| `'paralelo'` | Mercado paralelo de Venezuela (bolívar y euro), de DolarApi |
| `'auto_frankfurter'` | El resto de monedas, de Frankfurter |
| `'manual'` | Escrita por el usuario |

Leer MUST tolerar los valores antiguos: mayúsculas, `'auto'` y `null` (que es
`'manual'`).

Hay como mucho una fila por moneda, fuente y día (el del teléfono, no el de
UTC). Guardar otra MUST sustituir solo la de la misma fuente: escribir una
tasa manual NO MUST borrar las automáticas, ni al revés.

---

### Requirement: Qué tasa se usa

Una tasa está vigente desde su día hasta que llega otra más nueva. Para un día
MUST elegirse, en este orden:

1. la del mercado venezolano preferido (o una que no sea de ninguno de los
   dos) antes que la del otro mercado;
2. la del día más cercano;
3. la manual, luego la de la fuente preferida y luego el resto.

#### Scenario: Una tasa manual dura ese día

- GIVEN una tasa manual de hoy y las automáticas de hoy
- THEN se usa la manual
- AND mañana, cuando lleguen las nuevas, se usan las automáticas

#### Scenario: Solo hay tasa del otro mercado

- GIVEN la fuente preferida es BCV y del bolívar solo hay filas `paralelo`
- THEN se usa la del paralelo, y se indica de qué fuente es

---

### Requirement: Sin tasa no se convierte

Cuando falta la tasa de alguna de las dos monedas, el resultado MUST ser
`null`. NO MUST tomarse como 1 a 1.

Los totales MUST dejar fuera esos importes y avisar de qué monedas faltan.

#### Scenario: Cuenta en una moneda sin tasa

- GIVEN 100 USD, una cuenta con 5.000 JPY y ninguna tasa del yen
- THEN el total es 100 USD
- AND se avisa de que falta la tasa de JPY

---

### Requirement: Saldos de fechas pasadas

El saldo de un día MUST convertir todo (el saldo inicial y los movimientos)
con la tasa vigente ese día. Los días anteriores a la primera tasa MUST usar
la más antigua.

---

### Requirement: Tasa aplicada de una transacción

`transactions.exchangeRateApplied` es un dato de cuando se creó, y NO MUST
usarse para calcular saldos:

- en gastos e ingresos, cuánto valía 1 unidad de la moneda de la cuenta en la
  moneda preferida;
- en transferencias entre monedas distintas, `valueInDestiny / value`. En las
  de la misma moneda es `null`.

---

### Requirement: Descarga automática

`RateRefreshService` MUST pedir solo las tasas de las monedas que el usuario
usa (cuentas, deudas, moneda preferida y las que ve en pantalla):

- con bolívares, las dos del bolívar y las dos del euro, de DolarApi;
- del resto, la de Frankfurter.

Se descargan al abrir la app si han pasado 12 horas, si alguna moneda aún no
tiene ninguna tasa, o cuando el usuario lo pide. Las criptomonedas y las
monedas creadas por el usuario son siempre manuales.

Si una descarga falla NO MUST guardarse nada de esa moneda, ni deducirse de
otra que no se descargó, y MUST volver a intentarse la próxima vez.

#### Scenario: Falla el dólar pero responde el euro

- GIVEN DolarApi devuelve los bolívares por euro, pero no los del dólar
- THEN NO MUST guardarse ninguna de las dos

#### Scenario: Moneda que nadie publica

- GIVEN una cuenta en una moneda que Frankfurter no tiene
- WHEN el usuario actualiza las tasas
- THEN se le dice que esa tasa la tiene que escribir

---

### Requirement: Copia en la nube

Las tasas que se suben MUST llevar `base: 'USD'`. Las que no lo llevan son de
versiones anteriores, que las guardaban contra la moneda preferida: solo MUST
aceptarse si la moneda preferida es el dólar.
