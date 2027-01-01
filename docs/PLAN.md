# Plan de Nitido

Para continuar sin conocer la conversación de la que sale. Estado al 1 de enero de 2027. Rama:
`claude/binance-e-inicio-editable`. Antes de tocar código, leer [`AGENTS.md`](../AGENTS.md).

## Qué se busca

1. **Que registrar no canse.** Lo que se pueda capturar solo, se captura; lo demás, en dos toques.
2. **Que los números sean de fiar.** Ningún dinero contado dos veces.
3. **Que se vea limpio y se pueda editar** desde la app: colores y contenido de Inicio, sin valores
   fijos en el código.

## Hecho en esta rama

- **Binance contaba dos veces el mismo dinero.** Recargar dólares y después comprar USDT con ese
  saldo daba dos ingresos. Las compras con `paymentMethod: "Cash Balance"` ya no se proponen
  (`binance_api_profile.dart`). Las pagadas con tarjeta siguen siendo ingreso.
- **La bandeja mostraba el día de la captura.** Ahora muestra y ordena por la fecha del movimiento.
- Cada arreglo tiene una prueba que falla sin él. Versión subida a `1.0.0+27`.

## Siguiente, en este orden

### 1. Dejar la CI en verde

La suite completa pasa. Dos pruebas fallaban a veces: la de fusionar categorías esperaba un tiempo
fijo, y la de restaurar escondía un fallo real. Con la base de datos bloqueada al abrir, la app seguía
sin saber si quedó una restauración a medias y podía subir datos viejos. Ahora insiste 5 segundos y,
si no puede, no arranca (`restore_locked_database_test.dart`).

### 2. Inicio limpio y apariencia editable

**Programado en `claude/inicio-dinamico`, sin fusionar.** Detalle en la
[propuesta](../openspec/changes/editable-home-and-theme/proposal.md) y en la
[maqueta](../openspec/changes/editable-home-and-theme/mockup.html), que se abre en el navegador.

- Inicio queda igual al actualizar. Todo bloque se ordena, se oculta y se ajusta; lo nuevo viene apagado.
- Fondo a elegir (azulado, neutro, negro u otro). El resto de tonos se calcula a partir de él.
- Ojito junto al saldo, **solo arriba**.
- Encabezado que sigue al bajar, con el saldo y el período, **sin ojito**.
- Elegir qué bloques se ven, en el modo de edición que ya existe.
- Nivel de detalle (limpio, normal o detallado), y forma y tamaño de los botones.
- Todo sale de **Inicio → ⋯ → Personalizar Inicio**. El diseño guardado pasa a la versión 2: un teléfono
  con una versión anterior no lo entiende y muestra solo la parte de arriba, sin borrarlo. Actualizar todos.

### 3. Datos de la cuenta

- «Número de cuenta» en vez de «IBAN», que aquí nadie usa.
- Banco, teléfono y cédula de pago móvil, con un botón para copiarlos juntos.
- Últimos 4 dígitos de la tarjeta. Nunca el número completo, el código ni la clave.
- Son datos delicados: decidir antes si se sincronizan y cómo.

### 4. Registrar sin cansarse

- **Compartir el comprobante con Nitido.** El banco avisa de las entradas y de los pagos con tarjeta,
  pero no de los pagos móviles y transferencias que hace el propio usuario. Falta comprobar si la app
  del BDV deja compartir el comprobante o hacer captura.
- **Avisar de gastos olvidados** cuando el saldo real no coincide con el de la app.
- **Comisión de las recargas de Binance** (`totalFee`), que hoy no se muestra.

## Ya existe: no rehacerlo

En **Más**: movimientos recurrentes (se aceptan o se saltan, no se anotan solos), objetivos de
ahorro, presupuestos y deudas. También «Corregir saldo», «Pegar de la IA», la importación CSV y el
modo oculto.

## Solo se puede hacer desde el PC o el teléfono del usuario

- Compilar e instalar el APK firmado: las claves no están en el repositorio ni deben estarlo.
- Cargar los movimientos atrasados del banco y crear los recurrentes.

## Cómo trabajar

- Hablar en español, de tú, también en los textos de la app.
- Una vista se programa después de aprobar su maqueta.
- Cambios por PR, sin fusionar hasta que el usuario lo diga. Commits sin `Co-Authored-By`.
- **El repositorio es público:** nada de saldos, nombres, teléfonos ni referencias reales.
