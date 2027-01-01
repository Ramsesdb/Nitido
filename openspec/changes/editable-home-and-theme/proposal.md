# Inicio más limpio y apariencia editable

Estado: **maqueta v4 pendiente de aprobación**. No programar la vista hasta que el
usuario la apruebe. Maqueta interactiva: [`mockup.html`](mockup.html) (cifras inventadas).

## Por qué

El usuario ve Monekin más limpio y le gustan sus colores, el ojito en la cabecera y el
encabezado que aparece al bajar. Pide que sea útil, editable y sin valores fijos en el código.

Lo que hay hoy:

- El acento ya se elige (`SettingKey.accentColor`, `ColorPickerModal`) y hay negro puro
  (`SettingKey.amoledMode`).
- El fondo oscuro está fijo en `lib/core/presentation/theme.dart`: `0xFF121220`, `0xFF1A1A2E`,
  `0xFF222238` y `0xFF0A0A0F`. Su tono azulado es la diferencia con Monekin.
- Los bloques de abajo de Inicio se editan (`DashboardLayoutService`, `WidgetType`), pero la
  cabecera, el saldo, la gráfica, el período y gasto/ingreso están fijos en
  `lib/app/home/dashboard.page.dart`.
- No hay encabezado al bajar. Monekin lo tiene en `buildSmallHeader` de su `dashboard.page.dart`.

## Qué cambia

### Colores

- Un ajuste de color de fondo: Azulado (el actual, por defecto), Neutro (como Monekin), Negro y
  cualquier otro con el selector que ya existe.
- Tarjetas, campos, bordes y barra inferior se calculan a partir del fondo.
- Si el acento no se lee sobre el fondo elegido, se ajusta hasta un contraste de 4,5:1.
- El negro puro pasa a ser una opción del fondo; quien lo tenga activado lo conserva.
- Botón para restablecer.

### Inicio

- Degradado arriba, calculado con el acento y el fondo elegidos.
- Saldo grande y centrado, con el ojito al lado. El ojito va **solo arriba**, no en el encabezado
  que sigue al bajar.
- Debajo del saldo: cambio contra el mes pasado, tasa en uso (al tocarla se elige BCV o Paralelo) y
  botones para ver el total en otra moneda.
- Encabezado al bajar: saldo y período. El período se cambia desde ahí.
- Accesos rápidos redondos con su nombre (los de `quickUse`).
- Bloque nuevo «Por moneda»: el saldo sumado de las cuentas de cada moneda.
- Botón «Editar Inicio» al final, que abre el modo de edición que ya existe. Ahí se muestra u oculta
  cada bloque. La gráfica del saldo viene apagada.

## A tener en cuenta

- Los ajustes nuevos van al final de su enum, y los diseños de Inicio guardados deben seguir
  abriéndose.
- El encabezado al bajar respeta el modo privado y las cuentas del modo oculto.
- Con un fondo de tono medio (gris) ningún texto llega a 4,5:1 en todas las superficies: limitar los
  fondos a claros u oscuros.
- Probar tema claro, tema oscuro, negro puro y el texto más grande.

## Por decidir con el usuario

- Aprobar la maqueta.
- Si el fondo se elige también para el tema claro, o solo para el oscuro.

# Otras ideas propuestas, sin aprobar

- **Datos de la cuenta:** «Número de cuenta» en vez de IBAN, datos de pago móvil con un botón para
  copiarlos y los últimos 4 dígitos de la tarjeta. Nunca el número completo, el código ni la clave.
  Revisar antes cómo se sincronizan.
- **Compartir el comprobante del banco con Nitido** para registrar pagos móviles y transferencias
  que el banco no notifica. Falta saber si la app del BDV deja compartirlo.
- **Avisar de gastos olvidados** comparando el saldo real con el de la app.
- **Comisión de las recargas de Binance:** la respuesta trae `totalFee` y hoy no se muestra.
