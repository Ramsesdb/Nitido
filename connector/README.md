# Buzón de Nitido (conector para Claude)

Un servidor pequeño para Cloudflare Workers (plan gratis). Claude **propone**
movimientos y quedan en el buzón. La app Nitido los recoge y aparecen en
«Por revisar», donde tú los confirmas. La IA no puede borrar, editar ni
confirmar nada, y no ve tus saldos ni tus movimientos.

```
Claude --(/mcp, CLAVE_IA)--> buzón <--(/app, CLAVE_APP)-- app Nitido
```

| Herramienta de Claude | Qué hace |
| --- | --- |
| `ver_catalogo` | Lee las cuentas y categorías que elegiste compartir |
| `proponer_movimientos` | Deja de 1 a 100 movimientos en el buzón |
| `ver_propuestas` | Ve qué espera en el buzón y cuántas se recogieron o caducaron |

## Desplegarlo desde el teléfono

Necesitas una cuenta gratis de Cloudflare, tu copia de Nitido en GitHub (con la
carpeta `connector/` en la rama principal) y las dos claves que genera la app en
«Conectar con Claude». No pegues las claves en un chat ni las guardes en el
repositorio. Los nombres de los botones de Cloudflare pueden variar un poco.

1. Abre `https://dash.cloudflare.com` en el navegador y entra o crea la cuenta.
   Si no ves algún botón, pide la versión de escritorio del sitio.
2. En **Workers & Pages** toca **Create application** y elige **GitHub**
   («Import a repository»). Autoriza a Cloudflare solo para el repositorio de
   Nitido y selecciónalo.
3. Configura:
   - **Project name**: `nitido-buzon` (igual que en `wrangler.jsonc`).
   - **Build command**: `npm ci`
   - **Deploy command**: `npx wrangler deploy` (el que viene puesto)
   - **Root directory** (puede estar en opciones avanzadas): `connector`
4. Toca **Save and Deploy** y espera a que termine bien. La primera vez puede
   pedirte un subdominio `workers.dev`: se verá en la dirección, así que no
   pongas tu nombre si no quieres.
5. En el Worker, **Settings > Variables and Secrets > Add**: tipo **Secret**,
   nombre `CLAVE_IA`, valor la clave de la IA que muestra la app. Añade otro,
   `CLAVE_APP`, con la clave de la app, y toca **Deploy**. Las dos deben ser
   distintas y de al menos 32 caracteres; sin ellas el buzón no abre.
6. Copia la dirección del Worker (**Settings > Domains & Routes**, termina en
   `.workers.dev`) y pégala en la app.
7. Prueba: abre esa dirección en el navegador. Debe salir
   `{"error":"no_autorizado",...}`: está en marcha y cerrado.

El buzón se vuelve a desplegar solo cuando cambia la rama principal. Para que no
lo haga con cada cambio de la app, en **Settings > Build > Build watch paths**
incluye solo `connector/*`, y en **Branch control** desactiva las compilaciones
de otras ramas.

Como el repositorio es público, las marcas de despliegue y los comentarios que
Cloudflare deja en GitHub se ven desde fuera, y sus enlaces pueden llevar datos
de tu cuenta. Si no quieres, desconecta el repositorio en los ajustes de
compilación después de desplegar: el Worker sigue funcionando.

## Conectarlo a Claude

En claude.ai desde el navegador (desde el teléfono no está probado; si no
aparece la opción, usa un ordenador):

1. Abre `https://claude.ai/customize/connectors` y toca **Add > Add custom
   connector**.
2. URL: `https://nitido-buzon.TU-SUBDOMINIO.workers.dev/mcp` (con `/mcp` al
   final). Nombre: `Nitido`. Toca **Continue** si aparece.
3. En el modo de acceso elige **API key** y pega solo la clave de la IA. Si
   pregunta en qué cabecera enviarla (**Send as**), elige
   **Authorization: Bearer**. Si no aparece «API key», elige **No sign-in** y en
   **Request headers** (quizá dentro de «Advanced») añade `authorization` con el
   valor `Bearer CLAVE_DE_LA_IA`: la palabra Bearer, un espacio y la clave.
4. Toca **Add** y, si aparece, **Connect**.

El plan gratis de Claude permite un solo conector propio. Una vez añadido sirve
en la web, el escritorio, el teléfono y Claude Code con la misma cuenta, todos
con la misma clave. También se puede añadir a mano en Claude Code:

```sh
claude mcp add --transport http nitido https://nitido-buzon.TU-SUBDOMINIO.workers.dev/mcp \
  --header "Authorization: Bearer CLAVE_DE_LA_IA"
```

La clave de un conector no se puede editar: para cambiarla, quítalo y añádelo
otra vez. En modo **Research** Claude usa herramientas sin pedir permiso: apaga
ahí este conector, o al menos `proponer_movimientos`.

Prueba: «Usa Nitido y propón un gasto de prueba de 1 USD». Abre la app, míralo
en «Por revisar» y recházalo.

Lo ya propuesto no se puede corregir desde Claude. Si le pides un cambio, propone
otro movimiento: rechaza el anterior en «Por revisar».

## Cambiar claves o desconectar

- Claves nuevas: en la app, «Desconectar» y empezar otra vez. Pon las que
  genere en Cloudflare (y **Deploy**) y vuelve a añadir el conector en Claude.
- Cortar el paso a la IA: borra el secreto `CLAVE_IA` (y **Deploy**).
- «Desconectar» en la app borra todo lo del buzón. Para quitarlo del todo, borra
  el Worker en Cloudflare.

## Privacidad y límites

- En Cloudflare quedan el catálogo que envía la app (nombres, moneda y tipo) y
  las propuestas hasta que se recogen. Lo no recogido se borra a los 30 días, y
  el catálogo 30 días después del último envío. Al recogerse, una propuesta
  pierde sus datos al momento y queda 7 días una marca sin datos; de las que se
  pierden sin recoger queda además la cuenta, sin nada de ellas. Cloudflare
  puede conservar un historial de recuperación de la base hasta 30 días.
- Claude ve el catálogo y lo que está en el buzón. Un recibo o un correo con
  instrucciones escondidas podría hacerle proponer algo falso: por eso nada
  entra sin tu confirmación.
- El buzón no guarda registros ni analítica y no llama a ningún otro servicio.
- Por día (desde las 00:00 UTC): 300 usos de las herramientas y 1000 filas de la
  IA, y 2000 peticiones de la app. Como mucho 500 propuestas en espera. Esos
  topes quedan muy por debajo de los del plan gratis de Cloudflare.

## Contrato para la app

La base es la dirección del Worker, solo `https`. Todas las peticiones llevan
`Authorization: Bearer <CLAVE_APP>`. Cuerpos y respuestas en JSON (UTF-8); las
horas en ISO 8601 UTC.

Envía siempre un `User-Agent` propio (p. ej. `Nitido/1.2.3`): en `workers.dev`
Cloudflare puede cortar los que traen por defecto algunas librerías antes de
llegar al buzón (error 1010). Una respuesta que no sea el JSON de este contrato,
como esa página o la de una dirección mal escrita, es un error más: no se
confirma nada y se reintenta después.

Las dos claves las genera la app: distintas, aleatorias y de al menos 32
caracteres sin espacios (por ejemplo, 32 bytes en base64url).

### `GET /app/estado` (sirve para probar la conexión)

```json
{
  "v": 1,
  "ia_configurada": true,
  "pendientes": 2,
  "caducadas": 0,
  "catalogo": {
    "actualizado": "2026-01-31T14:00:00.000Z",
    "caduca": "2026-03-02T14:00:00.000Z",
    "cuentas": 3,
    "categorias": 12
  },
  "ultimo_uso_ia": "2026-01-31T14:05:00.000Z",
  "caducidad_dias": { "propuestas": 30, "catalogo": 30 }
}
```

`catalogo` y `ultimo_uso_ia` pueden ser `null`. `caducadas` son las propuestas
que se borraron sin que la app las recogiera, desde que se conectó (o se borró)
el buzón. El total no baja con el tiempo: la app guarda el último que vio y
avisa al dueño cuando crece. Con `ia_configurada` en `false` falta el secreto
`CLAVE_IA`.

### `PUT /app/catalogo`

```json
{
  "cuentas": [{ "nombre": "Efectivo USD", "moneda": "USD" }],
  "categorias": [
    { "nombre": "Comida", "tipo": "gasto" },
    { "nombre": "Café", "tipo": "gasto", "padre": "Comida" }
  ]
}
```

Sustituye al anterior. Las dos listas son obligatorias (pueden ir vacías).
`tipo` es `gasto`, `ingreso` o `ambos`; `padre` es opcional. Como mucho 200
cuentas y 500 categorías, nombres de 1 a 100 caracteres sin repetir en su lista
y moneda de 3 a 5 letras. Cualquier otro campo se rechaza, para que nunca se
guarde más de lo elegido. Respuesta: `{ "ok": true, "caduca": "..." }`.

Envíalo al conectar y en cada recogida, para que no caduque.

### `GET /app/propuestas?limite=100`

`limite` de 1 a 500 (100 por defecto). Vienen de la más antigua a la más nueva,
y las filas de una misma llamada en su orden.

```json
{
  "propuestas": [
    {
      "id": "7f0c0d6e-1b1a-4c3e-9d55-2f6a1e8b4a10:1",
      "recibida": "2026-01-31T14:05:00.000Z",
      "caduca": "2026-03-02T14:05:00.000Z",
      "movimiento": {
        "tipo": "gasto",
        "importe": 12.5,
        "moneda": "USD",
        "fecha": "2026-01-31",
        "concepto": "Almuerzo",
        "cuenta": "Efectivo USD",
        "categoria": "Comida",
        "cuenta_destino": null,
        "importe_destino": null,
        "nota": null
      }
    }
  ],
  "hay_mas": false
}
```

`movimiento` es una fila del formato v1 de «Pegar de la IA», con todas las claves
(`null` si no hay dato): `{"v":1,"movimientos":[...]}` puede pasar por el mismo
validador. El importe es positivo, la fecha no lleva hora y `moneda` es la del
importe, que puede no ser la de la cuenta. Los textos van en una línea, con
`concepto` de hasta 200 caracteres y `nota` de hasta 500. Los nombres son los del catálogo que
había al proponer; sin catálogo, los que escribió la IA. La app debe comprobarlo
todo otra vez.

### `POST /app/propuestas/recogidas`

Cuerpo `{ "ids": ["7f0c..."] }`, de 1 a 500. Respuesta
`{ "recogidas": 1, "ignoradas": 0 }`. Confirmar dos veces o enviar un id
desconocido no es error: cuenta como ignorada.

El orden es obligatorio: **primero guardar en la app y después confirmar**. Si la
confirmación se pierde, la siguiente recogida trae el mismo `id`: úsalo como
referencia (`ai:<id>`) para no importarlo dos veces.

El `id` es `<llamada>:<fila>`. Las filas con la misma `<llamada>` son movimientos
distintos entre sí. Dos de llamadas distintas pueden ser el mismo propuesto dos
veces: la app tiene que marcarlo como posible duplicado. Con `ai:<id>` tal cual,
la comparación de «Pegar de la IA» ya lo hace así.

### `DELETE /app/buzon`

Borra propuestas, catálogo, contadores y último uso. Respuesta `{ "ok": true }`.
No tiene límite diario.

### Errores

`{ "error": "codigo", "mensaje": "...", "detalles": ["..."] }`. `detalles` solo
aparece cuando el catálogo no vale.

| HTTP | `error` | Cuándo |
| --- | --- | --- |
| 400 | `peticion_invalida` | No es JSON o los campos no valen |
| 401 | `no_autorizado` | Falta la clave, no es la de ese lado o no está configurada |
| 401 | `claves_iguales` | `CLAVE_IA` y `CLAVE_APP` son la misma |
| 404 | `no_existe` | Dirección desconocida |
| 405 | `metodo_no_permitido` | Con cabecera `Allow` |
| 413 | `demasiado_grande` | Más de 128 KB |
| 429 | `limite_diario` | Con cabecera `Retry-After` en segundos |
| 500 | `error_interno` | Reintentar más tarde |

Sin red o con cualquier error no se pierde nada: las propuestas siguen en el
buzón.

## MCP (`/mcp`)

Streamable HTTP sin sesiones, con `Authorization: Bearer <CLAVE_IA>`. Admite las
versiones del protocolo de 2024-11-05 a 2025-11-25 y la 2026-07-28. `GET` y
`DELETE` responden 405. El cuerpo puede ocupar 256 KB como mucho. Con una
cabecera `Origin` que no sea la del buzón, `claude.ai` o `claude.com` (una página
de otra web), responde 403.

Cada herramienta responde con un texto JSON:

- `ver_catalogo`: `{ actualizado, caduca, cuentas, categorias }`, o
  `{ catalogo: null, nota }` si no hay.
- `proponer_movimientos({ movimientos, son_nuevos? })`:
  `{ recibidos, repetidos, errores, filas, notas }`. Cada fila es
  `{ fila, estado, id?, avisos?, errores? }` con `estado` `recibido`, `repetido`
  o `error`.
  - Una fila igual a otra recibida en los últimos 10 minutos (mismo tipo,
    importes, moneda, fecha, cuentas y categoría, y mismo concepto y nota sin
    mirar tildes ni mayúsculas) es un reintento: `repetido`, aunque la app ya la
    haya recogido. Pasado ese rato es un movimiento nuevo. Dos filas iguales en
    la misma llamada se guardan las dos. `son_nuevos: true` guarda aunque se
    repitan.
  - Se comprueba tipo, importe positivo, moneda, fecha real, no futura y desde
    2000, nombres del catálogo (sirven sin tildes ni mayúsculas si solo hay uno
    así), categoría del mismo tipo y, en las transferencias, que no lleven
    categoría y sean entre cuentas distintas.
- `ver_propuestas`:
  `{ esperando_a_la_app, recogidas, caducadas, propuestas }`, con hasta 100
  propuestas; recogidas y caducadas son las de los últimos 7 días.

Al pasar el límite del día las herramientas responden con error (`isError`).

## Desarrollo

Con Node 22.19 o posterior:

```sh
npm ci
npm test            # dentro de workerd, con el cliente oficial del SDK de MCP
npm run typecheck
npm run dev         # local; las claves de prueba van en .dev.vars (no se sube)
```

El buzón es un Durable Object con SQLite (`src/mailbox.ts`), declarado en
`wrangler.jsonc`, sin identificadores de ninguna cuenta.
