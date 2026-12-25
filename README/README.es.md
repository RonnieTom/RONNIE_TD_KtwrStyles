# RONNIE_TD_KtwrStyles

🌐 **Idioma / Language:** [English](README.en.md) | [简体中文](README.zh-CN.md) | [한국어](README.ko.md) | [日本語](README.ja.md) | **Español** | [العربية](README.ar.md)

![KTWR · Ko's Tactical Weapon Reanimations](../docs/media/ktwr-banner.png)

> Un sistema de animaciones de armas para FiveM basado en **Ko's Tactical Weapon Reanimations (KTWR)** — 41 animaciones
> tácticas de manejo de armas, elegidas de forma independiente por cada jugador y aplicadas automáticamente según
> el arma en mano, el estado de sigilo y el estado de cobertura.

**Versión** 1.0.1 · **Autor** RONNIE TOM (TT) · **Licencia** [CC BY-NC-SA 4.0](../LICENSE)

## Contenido

- [Vista previa](#vista-previa)
- [Instalación](#instalación)
- [Uso](#uso)
- [Configuración](#configuración)
- [Adaptadores](#adaptadores)
- [Diseño basado en eventos y sincronización](#diseño-basado-en-eventos-y-sincronización)
- [Estructura del proyecto](#estructura-del-proyecto)
- [Solución de problemas](#solución-de-problemas)
- [Soporte](#soporte)
- [Licencia](#licencia)
- [Créditos y aviso](#créditos-y-aviso)

---

## Vista previa

### GIFs (de la página de LCPDFR)

| Rifle · Apuntando | Rifle · En mano | Corriendo con el arma |
| :---: | :---: | :---: |
| ![Vista previa del rifle apuntando](../docs/media/ktwr-preview-rifle-aim-1.gif) | ![Vista previa del rifle en mano](../docs/media/ktwr-preview-rifle-aim-2.gif) | ![Vista previa corriendo con el arma](../docs/media/ktwr-preview-run.gif) |

### Capturas de pantalla (una selección de las 20 de la página de LCPDFR)

| | | |
| :---: | :---: | :---: |
| ![Rifle apuntando desde cobertura](../docs/media/lcpdfr-01-rifle-cover.jpg) | ![Rifle táctico](../docs/media/lcpdfr-02-rifle.jpg) | ![Pistola en mano](../docs/media/lcpdfr-03-pistol-torso.jpg) |
| ![Pistola apuntando](../docs/media/lcpdfr-04-pistol-aim.jpg) | ![Postura del rifle](../docs/media/lcpdfr-05-rifle-stand.jpg) | ![Caminando con el rifle](../docs/media/lcpdfr-06-rifle-walk.jpg) |
| ![Pistola en cobertura](../docs/media/lcpdfr-07-pistol-cover.jpg) | ![Pistola de noche](../docs/media/lcpdfr-08-pistol-night.jpg) | |

<details>
<summary><b>Vistas previas de estilos (11 imágenes de las imágenes [Preview] del paquete original)</b></summary>

| | | |
| :---: | :---: | :---: |
| ![Pistola · Movimiento — Position SUL](../docs/media/styles/pistol-move-sul.jpg) | ![Pistola · Movimiento — Low Ready](../docs/media/styles/pistol-move-low-ready.jpg) | ![Pistola · Movimiento — Temple Index](../docs/media/styles/pistol-move-temple-index.jpg) |
| Pistola · Movimiento — Position SUL | Pistola · Movimiento — Low Ready | Pistola · Movimiento — Temple Index |
| ![Pistola · Movimiento — Chest Ready](../docs/media/styles/pistol-move-chest-ready.jpg) | ![Pistola · Cobertura — Position SUL](../docs/media/styles/pistol-cover-sul.jpg) | ![Pistola · Sigilo — Compressed Ready](../docs/media/styles/pistol-stealth-compressed-ready.jpg) |
| Pistola · Movimiento — Chest Ready | Pistola · Cobertura — Position SUL | Pistola · Sigilo — Compressed Ready |
| ![Rifle · Movimiento — Position SUL](../docs/media/styles/rifle-move-sul.jpg) | ![Rifle · Movimiento — Low Ready](../docs/media/styles/rifle-move-low-ready.jpg) | ![Rifle · Movimiento — High Port](../docs/media/styles/rifle-move-high-port.jpg) |
| Rifle · Movimiento — Position SUL | Rifle · Movimiento — Low Ready | Rifle · Movimiento — High Port |
| ![Rifle · Movimiento — Relaxed Cradle](../docs/media/styles/rifle-move-relaxed-cradle.jpg) | ![Rifle · Sigilo — High Ready](../docs/media/styles/rifle-stealth-high-ready.jpg) | |
| Rifle · Movimiento — Relaxed Cradle | Rifle · Sigilo — High Ready | |

</details>

---

## Instalación

1. Coloca la carpeta completa `RONNIE_TD_KtwrStyles` en `resources/` de tu servidor.
2. Añade esto a `server.cfg`:

```cfg
ensure ox_lib
ensure RONNIE_TD_KtwrStyles
```

**Requisitos**

| Elemento | Requisito |
| --- | --- |
| Juego | GTA V (FiveM) |
| Servidor | FXServer, `lua54 'yes'` |
| Obligatorio | [`ox_lib`](https://github.com/overextended/ox_lib) (`lib.onCache` / `lib.notify`) |
| Opcional | inventario (`ox_inventory`, etc.), librerías de menús y notificaciones — consulta [Adaptadores](#adaptadores) |

- Un inventario como `ox_inventory` (u otro compatible) solo es necesario para leer las armas que lleva el jugador; sin él, el recurso sigue funcionando en **modo independiente** (ruleta de armas de GTA V).
- Otros recursos que cambian los clipsets de movimiento de las armas (otros paquetes de animaciones de armas) se sobrescribirán entre sí — mantén habilitado solo uno.

---

## Uso

| Comando | Descripción |
| --- | --- |
| `/ktwrstyle` | Abre el menú de posturas de arma |
| `/ktwrdebug` | Muestra en F8 la selección actual y el estado de carga del clipset |

**Export** (el id del menú padre es opcional y se usa para volver atrás):

```lua
exports.RONNIE_TD_KtwrStyles:openStyleMenu('ox_inventory_settings')
```

**Menú**

```
Postura de arma
├─ Posturas predeterminadas  →  Pistola · Movimiento / Rifle · Movimiento / Pistola · Sigilo / Rifle · Sigilo / Pistola · Cobertura
├─ Posturas por arma         →  elige un arma → Movimiento / Sigilo / Cobertura
└─ Restablecer todo por defecto
```

> Las etiquetas dentro del juego se incluyen en inglés. Para adaptarlas a tu idioma, edita los campos `label` de
> `config/animations/*.lua` y `config/weapons/*.lua`; los títulos de los menús y los textos de las notificaciones están en `client/main.lua`.

**Reglas de aplicación**

| Situación | Estilo usado |
| --- | --- |
| Grupo de pistola (incluye pistola eléctrica, gas pimienta y otras armas configuradas) | Pistola · Movimiento / Sigilo / Cobertura |
| Grupo de rifle (subfusil / rifle / escopeta / francotirador / ametralladora, etc.) | Rifle · Movimiento / Sigilo |
| Desarmado + sigilo | `ktwr_stealth_unarmed` |
| Sin estilo seleccionado | Predeterminado del juego |
| Ajuste por arma frente a categoría predeterminada | Gana el ajuste por arma |
| Muerte / entrar en un vehículo | Se borra automáticamente; se restaura al reaparecer / salir del vehículo |

- La selección se guarda en el KVP `ktwr_style_v2` (con lectura de respaldo del antiguo `ktwr_style_v1`).
- Las armas que no figuran en `config/weapons/` usan como respaldo el grupo de armas de GTA (`GROUP_PISTOL` → pistola; SMG / RIFLE / SHOTGUN / SNIPER / MG / HEAVY → rifle).

---

## Configuración

```
config/
├─ init.lua                interruptores principales
├─ weapons/
│  ├─ pistol.lua           armas de la clase pistola
│  └─ rifle.lua            armas de la clase rifle
└─ animations/
   ├─ pistol_move.lua      Pistola · Movimiento
   ├─ rifle_move.lua       Rifle · Movimiento
   ├─ pistol_stealth.lua   Pistola · Sigilo
   ├─ rifle_stealth.lua    Rifle · Sigilo
   └─ cover.lua             Pistola · Cobertura
```

### `config/init.lua`

| Ajuste | Predeterminado | Descripción |
| --- | --- | --- |
| `Config.UseCore` | `true` | **Configuración principal**: activa las posturas predeterminadas (elegidas por categoría). `false` = usar solo las posturas por arma |
| `Config.UseInventory` | `true` | **Configuración de inventario**: `true` lee las armas del inventario; `false` = modo independiente (ruleta de armas de GTA V) |
| `Config.InventoryProvider` | `'auto'` | Adaptador de inventario, consulta [Inventario](#inventario) |
| `Config.MenuProvider` | `'auto'` | Adaptador de menús, consulta [Menús](#menús) |
| `Config.NotifyProvider` | `'auto'` | Adaptador de notificaciones, consulta [Notificaciones](#notificaciones) |
| `Config.UpdateInterval` | `500` | Intervalo de comprobación de sigilo (ms); **solo se ejecuta mientras hay un estilo seleccionado** |
| `Config.UnarmedStealth` | `'ktwr_stealth_unarmed'` | clipset usado para el sigilo desarmado |
| `Config.Debug` | `false` | Registros de depuración (F8) |

### `config/weapons/`

`pistol.lua` / `rifle.lua`: cada entrada es `{ name = 'WEAPON_xxx', label = 'Nombre visible' }`.

- Las armas incluidas en un archivo usan el grupo de posturas de ese archivo (pistola o rifle).
- Las armas que no aparecen en ninguno de los dos archivos usan como respaldo el grupo de armas de GTA en tiempo de ejecución.
- Para añadir armas o cambiar su grupo, edita estos dos archivos.

```lua
-- config/weapons/pistol.lua
Config.Weapons['pistol'] = {
    { name = 'WEAPON_PISTOL', label = 'Pistola' },
    { name = 'WEAPON_COMBATPISTOL', label = 'Pistola de combate' },
}
```

### `config/animations/`

Cada archivo es una categoría (`Config.Categories` sigue el orden de carga de `fxmanifest.lua`):

```lua
Config.Categories[#Config.Categories + 1] = {
    key = 'pistolMove',               -- clave de la categoría
    label = 'Pistola · Movimiento',  -- etiqueta del menú
    field = 'move',                   -- move / stealth / cover (se usa para los ajustes por arma)
    styles = {
        { label = 'Postura SUL', clipset = 'ktwr_p_move_positionsul' },
        -- ...
    },
}
```

- Para añadir una categoría: crea `config/animations/xxx.lua` y añádelo a `shared_scripts` en `fxmanifest.lua`.
- `clipset` debe coincidir con los nombres de `data/clip_sets.xml` y `stream/`.

---

## Adaptadores

Todas las opciones `Config.*Provider` aceptan `'auto'` (detectar los recursos iniciados) o un nombre explícito. Cada llamada a un adaptador está envuelta en `pcall`, de modo que una librería ausente recurre a una alternativa segura en lugar de romper el recurso.

### Inventario

`Config.InventoryProvider`:

| Proveedor | Cómo se leen las armas |
| --- | --- |
| `ox_inventory` | `GetPlayerItems()` + `Items()` |
| `qb-inventory` / `ps-inventory` / `lj-inventory` | `PlayerData.items` de QBCore (`type == 'weapon'`) |
| `qs-inventory` | Prueba `exports['qs-inventory']:GetPlayerItems()` y, si falla, recurre a QBCore |
| `codem-inventory` | Prueba los exports habituales de `codem-inventoryv2` / `codem-inventory` y, si fallan, recurre a QBCore |
| `core_inventory` · `mf-inventory` · `origen_inventory` · `tgiann-inventory` · `jaksam_inventory` · `ak47_inventory` · `nd_inventory` · `one_inventory` · `devix-inventory` | Sondeo genérico de exports (`GetPlayerItems` / `GetPlayerInventory` / `GetInventory` / `GetInventoryItems` / `GetItems`, etc.) → si falla, recurre a QBCore / ESX |
| `esx` | `PlayerData.inventory` de ESX |
| `standalone` | **Modo independiente**: sin inventario; ruleta de armas de GTA V (`HasPedGotWeapon` enumera las armas que lleva el jugador) |

**Orden de detección automática**: `ox_inventory` → `qs-inventory` → `qb-inventory` → `ps-inventory` → `lj-inventory` → `codem-inventory` → `core_inventory` → `mf-inventory` → `origen_inventory` → `tgiann-inventory` → `jaksam_inventory` → `ak47_inventory` → `nd_inventory` → `one_inventory` → `devix-inventory` → `es_extended` → `qb-core` → modo independiente.

**Modo independiente** (`Config.UseInventory = false`): la lista de armas del menú procede de `HasPedGotWeapon` (las armas que el jugador lleva en ese momento), y el arma en la mano se identifica con `GetSelectedPedWeapon` — sin ninguna dependencia del inventario.

**Inventario personalizado**: añade una entrada a la tabla `providers` de `client/modules/inventory.lua`:

```lua
['my_inventory'] = {
    detect = 'my_inventory',           -- nombre del recurso
    read = function()                  -- devuelve { { name = 'WEAPON_XXX', label = 'Nombre' }, ... }
        return myExport()
    end,
},
```

### Menús

`Config.MenuProvider`:

| Proveedor | Cómo se abre el menú |
| --- | --- |
| `ox_lib` (predeterminado) | `lib.registerContext` / `lib.showContext` |
| `qb-menu` | `exports['qb-menu']:openMenu({ header, txt, action })` |
| `nh-context` | `TriggerEvent('nh-context:sendMenu', items)` (las opciones devuelven la llamada a través de `params.event`) |
| `esx_context` | `ESX.OpenContext('right', elements, onSelect)` |
| `esx_menu_default` | `ESX.UI.Menu.Open('default', …)` |
| `custom` | Define `function Config.CustomMenu(def, show)` en `config/init.lua` y conecta tu propia librería de menús |

Los menús se definen con la estructura de contexto de ox_lib (`id / title / menu / options`) y el adaptador los traduce al formato de la librería de menús elegida.
Para conectar otra librería de menús, implementa `Config.CustomMenu` en `config/init.lua`:

```lua
-- Config.MenuProvider = 'custom'
function Config.CustomMenu(def, show)
    -- def = {
    --     id = 'ktwr_style:main',
    --     title = 'Postura de arma',
    --     menu = nil,              -- id del menú padre (para el botón de volver)
    --     options = {
    --         { title = '…', description = '…', icon = '…', arrow = true, onSelect = function() end },
    --     },
    -- }
    MyMenu.open(def, function(id) show(id) end)
end
```

### Notificaciones

`Config.NotifyProvider`:

| Proveedor | Llamada |
| --- | --- |
| `ox_lib` (predeterminado) | `lib.notify({ title, description, type })` |
| `okokNotify` | `exports['okokNotify']:Alert(title, message, 5000, type)` |
| `vms_notify` | `exports['vms_notify']:Notification(title, message, 5000, color, icon)` |
| `esx_notify` | `exports['esx_notify']:Notify(type, message, 5000)` |
| `mythic_notify` | `exports.mythic_notify:SendAlert(type, message, 5000)` |
| `brutal_notify` | `exports.brutal_notify:SendAlert(title, message, 5000, type, 'default')` |
| `wasabi_notify` | `exports.wasabi_notify:notify(type, title, message, 5000)` |
| `pNotify` | `exports.pNotify:SendNotification({ text, type, timeout })` |
| `t-notify` | `exports['t-notify']:Notify(title, message, type, 5000)` |
| `qb` / `qbcore` | QBCore `Functions.Notify(message, type, 5000)` |
| `esx` | `TriggerEvent('esx:showNotification', message)` |
| `none` | Sin notificaciones |

> Si falla una llamada de notificación, se recurre a `lib.notify`.
> `'auto'` comprueba `okokNotify` → `vms_notify` → `esx_notify` → `mythic_notify` → `brutal_notify` →
> `wasabi_notify` → `pNotify` → `t-notify`, y usa `ox_lib` si ninguno de ellos está iniciado.

---

## Diseño basado en eventos y sincronización

**No hay sondeos persistentes con `while true`.** Solo se hace trabajo cuando ocurre un evento o un cambio de estado:

```
onSelect del menú
lib.onCache('weapon' | 'ped' | 'vehicle')
vigilante de sigilo (solo existe mientras hay un estilo seleccionado)
        │
        ▼
   pushResolved()  ← resuelve el clipset según el grupo de arma / sigilo / ajustes
        │
        ├─ applyResolved(ped, res) en local
        └─ TriggerServerEvent('ktwr_style:state', res)
                 │  validación de lista blanca en server/main.lua
                 ▼
        Player(src).state:set('ktwrResolved', clean, true)
                 │  state bag replicado a todos los clientes
                 ▼
        AddStateBagChangeHandler('ktwrResolved') → applyResolved(ped, res)
```

| Disparador | Mecanismo |
| --- | --- |
| Cambio de arma | `lib.onCache('weapon', …)` |
| Cambio de ped / reaparición | `lib.onCache('ped', …)` |
| Entrar / salir de un vehículo | `lib.onCache('vehicle', …)` |
| Selección en el menú | `pushResolved()` dentro de `onSelect` |
| Otros jugadores | `AddStateBagChangeHandler('ktwrResolved', …)` |
| Alternar sigilo | Vigilante temporal que se inicia al seleccionar un estilo; se detiene cuando no hay nada seleccionado |
| Carga del clipset | Hilo temporal `whenLoaded()`; termina en cuanto se carga |
| Inicio | Un escaneo puntual con `GetActivePlayers()` + `pushResolved()` inicial |

- Sin estilo seleccionado: no se comprueba nada ni se aplica nada.
- La sincronización usa state bags (`ktwrStyle` guarda la selección y `ktwrResolved` el resultado resuelto) — no se consulta periódicamente a los jugadores cercanos.
- Todos los cambios realizados en un ped se restablecen en `clearPed` / `onResourceStop`.

---

## Estructura del proyecto

```
RONNIE_TD_KtwrStyles/
├─ fxmanifest.lua
├─ LICENSE                     CC BY-NC-SA 4.0
├─ LICENSE-CUSTOM              declaración adicional del autor
├─ config/
│  ├─ init.lua
│  ├─ weapons/{pistol,rifle}.lua
│  └─ animations/{pistol_move,rifle_move,pistol_stealth,rifle_stealth,cover}.lua
├─ client/
│  ├─ main.lua                 menús, selección, resolución, sincronización
│  └─ modules/
│     ├─ menu.lua              adaptador de menús
│     ├─ notify.lua            adaptador de notificaciones
│     └─ inventory.lua         adaptador de inventario
├─ server/
│  ├─ banner.lua               banner de inicio + comprobación de actualizaciones
│  └─ main.lua                 validación + state bag
├─ data/clip_sets.xml          41 clipsets (fwClipSetManager)
├─ stream/                     41 diccionarios de animación (ktwr_*.ycd)
├─ docs/media/                 capturas / GIF (página de LCPDFR y pack KTWR original)
├─ README.md                   Inglés (predeterminado de GitHub)
└─ README/                     README traducidos
   ├─ README.en.md             Inglés
   ├─ README.zh-CN.md          简体中文
   ├─ README.ko.md             한국어
   ├─ README.ja.md             日本語
   ├─ README.es.md             Español (este archivo)
   └─ README.ar.md             العربية
```

---

## Solución de problemas

- **Error al cargar el clipset**: comprueba que `stream/` y `data/clip_sets.xml` estén completos; busca `[RONNIE_TD_KtwrStyles] clipset failed to load: <name>` en F8.
- **`/ktwrdebug`**: imprime la selección actual por categoría, si cada clipset está cargado y los ajustes por arma configurados.
- **No se leen armas del inventario**: comprueba que `Config.InventoryProvider` apunte al inventario correcto; también puedes poner `Config.UseInventory = false` para usar el modo independiente.
- **No hay menú ni notificaciones**: comprueba `Config.MenuProvider` / `Config.NotifyProvider`; `ox_lib` debe estar en tu lista de `ensure`.
- **Cierre inesperado al cambiar de estilo**: asegúrate de usar el `stream/` de este repositorio (los hashes de animación se han hecho únicos) y no mezcles los archivos YCD originales.
- **Los cambios de configuración no surten efecto**: `restart RONNIE_TD_KtwrStyles`.
- **Registros detallados**: con `Config.Debug = true`, F8 muestra `clipset loaded` y `switch: A -> B`.

---

## Soporte

Si tienes algún problema, abre un issue en [GitHub](https://github.com/RonnieTom/RONNIE_TD_KtwrStyles/issues). Responderé lo antes posible.

---

## Licencia

Este repositorio se publica bajo la licencia pública **Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International** (**CC BY-NC-SA 4.0**).

- Puedes compartir y adaptar el material.
- Debes dar crédito a **RONNIE TOM (TT)**.
- No puedes usarlo con fines comerciales.
- Si lo modificas, debes distribuir tu contribución bajo la misma licencia.
- Cualquier copia modificada debe conservar el nombre original del recurso `RONNIE_TD_KtwrStyles`. No lo renombres.

Consulta [LICENSE](../LICENSE) para ver los términos oficiales.
La declaración adicional del autor está en [LICENSE-CUSTOM](../LICENSE-CUSTOM).
Las animaciones y las imágenes pertenecen a sus autores originales y no están cubiertas por esta licencia.

---

## Créditos y aviso

- **Animaciones**: Ko's Tactical Weapon Reanimations 1.2.0, de **Mr.KobraX** ([página de LCPDFR](https://www.lcpdfr.com/downloads/gta5mods/character/54273-kos-tactical-weapon-reanimations/)).
  Las animaciones de este recurso fueron reempaquetadas y recategorizadas por **RONNIE TOM (TT)**. No son iguales al pack KTWR original. Todos los derechos de las animaciones pertenecen al autor original — respeta las condiciones del recurso original.
- **Recursos de imagen**: las capturas de juego y los GIF de `docs/media/` proceden de la galería de la [página de LCPDFR](https://www.lcpdfr.com/downloads/gta5mods/character/54273-kos-tactical-weapon-reanimations/); las vistas previas de estilos proceden de las imágenes `[Preview]` del paquete original. Todos los derechos de las imágenes pertenecen al autor original.
- **Script**: RONNIE TOM (TT).
- **Agradecimientos**: [**Echo911LA - CN**](https://servers.fivem.net/servers/detail/dg3g9a3) por las pruebas en el servidor.
- **Aviso**: este recurso se publica de forma gratuita y puede usarse en cualquier servidor de FiveM. Respeta los términos de la licencia. Las copias modificadas deben conservar el nombre original `RONNIE_TD_KtwrStyles`.

**Registro de cambios**: las notas de la versión se publican en la página de [Releases](https://github.com/RonnieTom/RONNIE_TD_KtwrStyles/releases).

**Traducciones**: [English](README.en.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [العربية](README.ar.md). Todas las traducciones están en la carpeta `README/`. Para añadir un idioma, traduce este README a `README.<lang>.md` en esa carpeta y añádelo a la barra de idiomas de la parte superior.
