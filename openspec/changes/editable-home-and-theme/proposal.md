# Inicio más limpio y apariencia editable

Estado: **programado**. El usuario aprobó la maqueta v5 con la condición de que todo se pueda elegir.
Maqueta interactiva: [`mockup.html`](mockup.html) (cifras inventadas).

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

El usuario rechazó la v4 porque quitaba cosas. Regla: **al actualizar, Inicio se ve igual que antes**.
Todo lo nuevo viene apagado y lo elige el usuario.

- La parte de arriba (saldo, período, gasto e ingreso) pasa a ser bloques como los demás: se ordenan,
  se ocultan y se ajustan en el modo de edición que ya existe.
- Ajustes del saldo: posición, BCV/Paralelo en dos botones o en uno, equivalente, cambio del período,
  ojito, botones de moneda y gráfica.
- Otros ajustes: iconos, equivalente y comparación en gasto e ingreso; accesos redondos o en tarjetas;
  cuentas en lista o carrusel y su cambio; euro y promedio en las tasas.
- Nuevo y apagado: saldos por moneda, degradado con el acento y encabezado que sigue al bajar, con
  saldo y período, **sin ojito**.
- Puntos de partida «Como hoy», «Tipo Monekin» y «Tipo Rial»: cambian el aspecto y nunca quitan un
  bloque visible.
- El botón `+` sigue redondo y translúcido si no se elige otra forma, tamaño o color. No se tocan la
  barra inferior ni el botón de IA.
- Nivel de detalle (limpio, normal o detallado) para todos los bloques a la vez, y tamaño del botón de
  la tasa y de la moneda. Lo pidió el usuario al aprobar la maqueta.
- Los puntos de partida no cambian los colores, que se eligen aparte. «Tipo Rial» añade el bloque de
  saldos por moneda si no está.

## A tener en cuenta

- Los ajustes nuevos van al final de su enum, y los diseños de Inicio guardados deben seguir
  abriéndose.
- El encabezado al bajar respeta el modo privado y las cuentas del modo oculto.
- Con un fondo de tono medio (gris) ningún texto llega a 4,5:1 en todas las superficies: limitar los
  fondos a claros u oscuros.
- Probar tema claro, tema oscuro, negro puro y el texto más grande.
- El diseño guardado pasa a la versión 2 (`DashboardLayoutMigrator`).

# Otras ideas propuestas, sin aprobar

- **Datos de la cuenta:** «Número de cuenta» en vez de IBAN, datos de pago móvil con un botón para
  copiarlos y los últimos 4 dígitos de la tarjeta. Nunca el número completo, el código ni la clave.
  Revisar antes cómo se sincronizan.
- **Compartir el comprobante del banco con Nitido** para registrar pagos móviles y transferencias
  que el banco no notifica. Falta saber si la app del BDV deja compartirlo.
- **Avisar de gastos olvidados** comparando el saldo real con el de la app.
- **Comisión de las recargas de Binance:** la respuesta trae `totalFee` y hoy no se muestra.
