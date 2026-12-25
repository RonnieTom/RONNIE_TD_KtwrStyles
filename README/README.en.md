# RONNIE_TD_KtwrStyles

🌐 **Language:** **English** | [简体中文](README.zh-CN.md) | [한국어](README.ko.md) | [日本語](README.ja.md) | [Español](README.es.md) | [العربية](README.ar.md)

![KTWR · Ko's Tactical Weapon Reanimations](../docs/media/ktwr-banner.png)

> A FiveM weapon animation system built on **Ko's Tactical Weapon Reanimations (KTWR)** — 41 tactical
> weapon-handling animations, chosen independently by each player and applied automatically based on
> the weapon in hand, stealth state and cover state.

**Version** 1.0.1 · **Author** RONNIE TOM (TT) · **License** [CC BY-NC-SA 4.0](../LICENSE)

## Contents

- [Preview](#preview)
- [Installation](#installation)
- [Usage](#usage)
- [Configuration](#configuration)
- [Adapters](#adapters)
- [Event-driven design & sync](#event-driven-design--sync)
- [Project structure](#project-structure)
- [Troubleshooting](#troubleshooting)
- [Support](#support)
- [License](#license)
- [Credits & notice](#credits--notice)

---

## Preview

### GIFs (from the LCPDFR page)

| Rifle · Aiming | Rifle · Holding | Running with weapon |
| :---: | :---: | :---: |
| ![Rifle aiming preview](../docs/media/ktwr-preview-rifle-aim-1.gif) | ![Rifle holding preview](../docs/media/ktwr-preview-rifle-aim-2.gif) | ![Running with weapon preview](../docs/media/ktwr-preview-run.gif) |

### Screenshots (selection from the 20 on the LCPDFR page)

| | | |
| :---: | :---: | :---: |
| ![Rifle aiming from cover](../docs/media/lcpdfr-01-rifle-cover.jpg) | ![Tactical rifle](../docs/media/lcpdfr-02-rifle.jpg) | ![Pistol holding](../docs/media/lcpdfr-03-pistol-torso.jpg) |
| ![Pistol aiming](../docs/media/lcpdfr-04-pistol-aim.jpg) | ![Rifle stance](../docs/media/lcpdfr-05-rifle-stand.jpg) | ![Rifle walking](../docs/media/lcpdfr-06-rifle-walk.jpg) |
| ![Pistol in cover](../docs/media/lcpdfr-07-pistol-cover.jpg) | ![Pistol at night](../docs/media/lcpdfr-08-pistol-night.jpg) | |

<details>
<summary><b>Style previews (11 images from the original pack's [Preview] images)</b></summary>

| | | |
| :---: | :---: | :---: |
| ![Pistol · Movement — Position SUL](../docs/media/styles/pistol-move-sul.jpg) | ![Pistol · Movement — Low Ready](../docs/media/styles/pistol-move-low-ready.jpg) | ![Pistol · Movement — Temple Index](../docs/media/styles/pistol-move-temple-index.jpg) |
| Pistol · Movement — Position SUL | Pistol · Movement — Low Ready | Pistol · Movement — Temple Index |
| ![Pistol · Movement — Chest Ready](../docs/media/styles/pistol-move-chest-ready.jpg) | ![Pistol · Cover — Position SUL](../docs/media/styles/pistol-cover-sul.jpg) | ![Pistol · Stealth — Compressed Ready](../docs/media/styles/pistol-stealth-compressed-ready.jpg) |
| Pistol · Movement — Chest Ready | Pistol · Cover — Position SUL | Pistol · Stealth — Compressed Ready |
| ![Rifle · Movement — Position SUL](../docs/media/styles/rifle-move-sul.jpg) | ![Rifle · Movement — Low Ready](../docs/media/styles/rifle-move-low-ready.jpg) | ![Rifle · Movement — High Port](../docs/media/styles/rifle-move-high-port.jpg) |
| Rifle · Movement — Position SUL | Rifle · Movement — Low Ready | Rifle · Movement — High Port |
| ![Rifle · Movement — Relaxed Cradle](../docs/media/styles/rifle-move-relaxed-cradle.jpg) | ![Rifle · Stealth — High Ready](../docs/media/styles/rifle-stealth-high-ready.jpg) | |
| Rifle · Movement — Relaxed Cradle | Rifle · Stealth — High Ready | |

</details>

---

## Installation

1. Drop the whole `RONNIE_TD_KtwrStyles` folder into your server's `resources/`.
2. Add this to `server.cfg`:

```cfg
ensure ox_lib
ensure RONNIE_TD_KtwrStyles
```

**Requirements**

| Item | Requirement |
| --- | --- |
| Game | GTA V (FiveM) |
| Server | FXServer, `lua54 'yes'` |
| Required | [`ox_lib`](https://github.com/overextended/ox_lib) (`lib.onCache` / `lib.notify`) |
| Optional | inventory (`ox_inventory`, etc.), menu and notification libraries — see [Adapters](#adapters) |

- An inventory such as `ox_inventory` (or another supported one) is only needed to read the weapons a player carries; without one, the resource still works in **standalone mode** (GTA V weapon wheel).
- Other resources that change weapon movement clipsets (other weapon animation packs) will override each other — keep only one enabled.

---

## Usage

| Command | Description |
| --- | --- |
| `/ktwrstyle` | Open the weapon stance menu |
| `/ktwrdebug` | Print the current selection and clipset load state to F8 |

**Export** (the parent menu id is optional and used for back navigation):

```lua
exports.RONNIE_TD_KtwrStyles:openStyleMenu('ox_inventory_settings')
```

**Menu**

```
Weapon Stance
├─ Default stances       →  Pistol · Movement / Rifle · Movement / Pistol · Stealth / Rifle · Stealth / Pistol · Cover
├─ Per-weapon stances    →  select a weapon → Movement / Stealth / Cover
└─ Reset all to default
```

> The in-game labels ship in English. To localize them, edit the `label` fields in
> `config/animations/*.lua` and `config/weapons/*.lua`; menu titles and notification strings are in `client/main.lua`.

**Application rules**

| Situation | Style used |
| --- | --- |
| Pistol group (includes stun gun, pepper spray and other configured weapons) | Pistol · Movement / Stealth / Cover |
| Rifle group (SMG / rifle / shotgun / sniper / MG, etc.) | Rifle · Movement / Stealth |
| Unarmed + stealth | `ktwr_stealth_unarmed` |
| No style selected | Game default |
| Per-weapon override vs default category | Per-weapon override wins |
| Death / entering a vehicle | Cleared automatically; restored on respawn / exit |

- Selection is stored in KVP `ktwr_style_v2` (falls back to reading the legacy `ktwr_style_v1`).
- Weapons not listed in `config/weapons/` fall back to the GTA weapon group (`GROUP_PISTOL` → pistol; SMG / RIFLE / SHOTGUN / SNIPER / MG / HEAVY → rifle).

---

## Configuration

```
config/
├─ init.lua                main switches
├─ weapons/
│  ├─ pistol.lua           pistol-class weapons
│  └─ rifle.lua            rifle-class weapons
└─ animations/
   ├─ pistol_move.lua      Pistol · Movement
   ├─ rifle_move.lua       Rifle · Movement
   ├─ pistol_stealth.lua   Pistol · Stealth
   ├─ rifle_stealth.lua    Rifle · Stealth
   └─ cover.lua             Pistol · Cover
```

### `config/init.lua`

| Setting | Default | Description |
| --- | --- | --- |
| `Config.UseCore` | `true` | **Core config**: enables the default stances (chosen per category). `false` = use only per-weapon stances |
| `Config.UseInventory` | `true` | **Inventory config**: `true` reads weapons from the inventory; `false` = standalone mode (GTA V weapon wheel) |
| `Config.InventoryProvider` | `'auto'` | Inventory adapter, see [Inventory](#inventory) |
| `Config.MenuProvider` | `'auto'` | Menu adapter, see [Menus](#menus) |
| `Config.NotifyProvider` | `'auto'` | Notification adapter, see [Notifications](#notifications) |
| `Config.UpdateInterval` | `500` | Stealth check interval (ms); **only runs while a style is selected** |
| `Config.UnarmedStealth` | `'ktwr_stealth_unarmed'` | clipset used for unarmed stealth |
| `Config.Debug` | `false` | Debug logs (F8) |

### `config/weapons/`

`pistol.lua` / `rifle.lua`, each entry is `{ name = 'WEAPON_xxx', label = 'Display name' }`.

- Weapons listed in a file use that file's stance group (pistol or rifle).
- Weapons not listed in either file fall back to the GTA weapon group at runtime.
- To add weapons or change their group, edit these two files.

```lua
-- config/weapons/pistol.lua
Config.Weapons['pistol'] = {
    { name = 'WEAPON_PISTOL', label = 'Pistol' },
    { name = 'WEAPON_COMBATPISTOL', label = 'Combat Pistol' },
}
```

### `config/animations/`

Each file is one category (`Config.Categories` follows the load order in `fxmanifest.lua`):

```lua
Config.Categories[#Config.Categories + 1] = {
    key = 'pistolMove',           -- category key
    label = 'Pistol · Movement',  -- menu label
    field = 'move',               -- move / stealth / cover (used for per-weapon overrides)
    styles = {
        { label = 'SUL Stance', clipset = 'ktwr_p_move_positionsul' },
        -- ...
    },
}
```

- To add a category: create `config/animations/xxx.lua` and add it to `shared_scripts` in `fxmanifest.lua`.
- `clipset` must match the names in `data/clip_sets.xml` and `stream/`.

---

## Adapters

All `Config.*Provider` options accept `'auto'` (detect started resources) or an explicit name. Every adapter call is wrapped in `pcall`, so a missing library falls back safely instead of breaking the resource.

### Inventory

`Config.InventoryProvider`:

| Provider | How weapons are read |
| --- | --- |
| `ox_inventory` | `GetPlayerItems()` + `Items()` |
| `qb-inventory` / `ps-inventory` / `lj-inventory` | QBCore `PlayerData.items` (`type == 'weapon'`) |
| `qs-inventory` | Tries `exports['qs-inventory']:GetPlayerItems()`, then falls back to QBCore |
| `codem-inventory` | Tries the common exports of `codem-inventoryv2` / `codem-inventory`, then QBCore |
| `core_inventory` · `mf-inventory` · `origen_inventory` · `tgiann-inventory` · `jaksam_inventory` · `ak47_inventory` · `nd_inventory` · `one_inventory` · `devix-inventory` | Generic export probing (`GetPlayerItems` / `GetPlayerInventory` / `GetInventory` / `GetInventoryItems` / `GetItems`, etc.) → falls back to QBCore / ESX |
| `esx` | ESX `PlayerData.inventory` |
| `standalone` | **Standalone**: no inventory; GTA V weapon wheel (`HasPedGotWeapon` enumerates the weapons the player holds) |

**Auto-detection order**: `ox_inventory` → `qs-inventory` → `qb-inventory` → `ps-inventory` → `lj-inventory` → `codem-inventory` → `core_inventory` → `mf-inventory` → `origen_inventory` → `tgiann-inventory` → `jaksam_inventory` → `ak47_inventory` → `nd_inventory` → `one_inventory` → `devix-inventory` → `es_extended` → `qb-core` → standalone.

**Standalone mode** (`Config.UseInventory = false`): the weapon list in the menu comes from `HasPedGotWeapon` (weapons the player currently holds), and the weapon in hand is identified with `GetSelectedPedWeapon` — no inventory dependency at all.

**Custom inventory**: add an entry to the `providers` table in `client/modules/inventory.lua`:

```lua
['my_inventory'] = {
    detect = 'my_inventory',           -- resource name
    read = function()                  -- return { { name = 'WEAPON_XXX', label = 'Name' }, ... }
        return myExport()
    end,
},
```

### Menus

`Config.MenuProvider`:

| Provider | How the menu is opened |
| --- | --- |
| `ox_lib` (default) | `lib.registerContext` / `lib.showContext` |
| `qb-menu` | `exports['qb-menu']:openMenu({ header, txt, action })` |
| `nh-context` | `TriggerEvent('nh-context:sendMenu', items)` (options call back via `params.event`) |
| `esx_context` | `ESX.OpenContext('right', elements, onSelect)` |
| `esx_menu_default` | `ESX.UI.Menu.Open('default', …)` |
| `custom` | Define `function Config.CustomMenu(def, show)` in `config/init.lua` and plug in your own menu library |

Menus are defined with the ox_lib context structure (`id / title / menu / options`) and translated by the adapter into the format of the chosen menu library.
To plug in another menu library, implement `Config.CustomMenu` in `config/init.lua`:

```lua
-- Config.MenuProvider = 'custom'
function Config.CustomMenu(def, show)
    -- def = {
    --     id = 'ktwr_style:main',
    --     title = 'Weapon Stance',
    --     menu = nil,              -- parent menu id (for the back button)
    --     options = {
    --         { title = '…', description = '…', icon = '…', arrow = true, onSelect = function() end },
    --     },
    -- }
    MyMenu.open(def, function(id) show(id) end)
end
```

### Notifications

`Config.NotifyProvider`:

| Provider | Call |
| --- | --- |
| `ox_lib` (default) | `lib.notify({ title, description, type })` |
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
| `none` | No notifications |

> If a notification call fails, it falls back to `lib.notify`.
> `'auto'` checks `okokNotify` → `vms_notify` → `esx_notify` → `mythic_notify` → `brutal_notify` →
> `wasabi_notify` → `pNotify` → `t-notify`, and uses `ox_lib` if none of them is started.

---

## Event-driven design & sync

**There is no persistent `while true` polling.** Work is only done when an event or state change happens:

```
menu onSelect
lib.onCache('weapon' | 'ped' | 'vehicle')
stealth watcher (exists only while a style is selected)
        │
        ▼
   pushResolved()  ← resolves the clipset from weapon group / stealth / overrides
        │
        ├─ applyResolved(ped, res) locally
        └─ TriggerServerEvent('ktwr_style:state', res)
                 │  allow-list validation in server/main.lua
                 ▼
        Player(src).state:set('ktwrResolved', clean, true)
                 │  state bag replicated to all clients
                 ▼
        AddStateBagChangeHandler('ktwrResolved') → applyResolved(ped, res)
```

| Trigger | Mechanism |
| --- | --- |
| Weapon switch | `lib.onCache('weapon', …)` |
| Ped change / respawn | `lib.onCache('ped', …)` |
| Entering / leaving a vehicle | `lib.onCache('vehicle', …)` |
| Menu selection | `pushResolved()` inside `onSelect` |
| Other players | `AddStateBagChangeHandler('ktwrResolved', …)` |
| Stealth toggle | Temporary watcher started when a style is selected; stops when nothing is selected |
| clipset loading | Temporary `whenLoaded()` thread; exits once loaded |
| Startup | One-off `GetActivePlayers()` scan + initial `pushResolved()` |

- With no style selected: no checking and no applying.
- Sync uses state bags (`ktwrStyle` stores the selection, `ktwrResolved` the resolved result) — no polling of nearby players.
- Every change made to a ped is reset in `clearPed` / `onResourceStop`.

---

## Project structure

```
RONNIE_TD_KtwrStyles/
├─ fxmanifest.lua
├─ LICENSE                     CC BY-NC-SA 4.0
├─ LICENSE-CUSTOM              author statement
├─ config/
│  ├─ init.lua
│  ├─ weapons/{pistol,rifle}.lua
│  └─ animations/{pistol_move,rifle_move,pistol_stealth,rifle_stealth,cover}.lua
├─ client/
│  ├─ main.lua                 menus, selection, resolution, sync
│  └─ modules/
│     ├─ menu.lua              menu adapter
│     ├─ notify.lua            notification adapter
│     └─ inventory.lua         inventory adapter
├─ server/
│  ├─ banner.lua               startup banner + update check
│  └─ main.lua                 validation + state bag
├─ data/clip_sets.xml          41 clipsets (fwClipSetManager)
├─ stream/                     41 animation dictionaries (ktwr_*.ycd)
├─ docs/media/                 screenshots / GIFs (LCPDFR page & original KTWR pack)
├─ README.md                   English (GitHub default)
└─ README/                     translated READMEs
   ├─ README.en.md             English (this file)
   ├─ README.zh-CN.md          简体中文
   ├─ README.ko.md             한국어
   ├─ README.ja.md             日本語
   ├─ README.es.md             Español
   └─ README.ar.md             العربية
```

---

## Troubleshooting

- **clipset failed to load**: check that `stream/` and `data/clip_sets.xml` are complete; look for `[RONNIE_TD_KtwrStyles] clipset failed to load: <name>` in F8.
- **`/ktwrdebug`**: prints the current selection per category, whether each clipset is loaded, and the configured per-weapon overrides.
- **No weapons read from the inventory**: check that `Config.InventoryProvider` points at the right inventory; you can also set `Config.UseInventory = false` to use standalone mode.
- **No menu / notifications**: check `Config.MenuProvider` / `Config.NotifyProvider`; `ox_lib` must be in your `ensure` list.
- **Crash when switching styles**: make sure you use the `stream/` from this repository (animation hashes have been made unique) and do not mix in the original YCD files.
- **Config changes not taking effect**: `restart RONNIE_TD_KtwrStyles`.
- **Verbose logs**: with `Config.Debug = true`, F8 logs `clipset loaded` and `switch: A -> B`.

---

## Support

If you have any problems, please open an issue on [GitHub](https://github.com/RonnieTom/RONNIE_TD_KtwrStyles/issues). I will reply as quickly as I can.

---

## License

This repository is licensed under the **Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International** license (**CC BY-NC-SA 4.0**).

- You may share and adapt the material.
- You must give credit to **RONNIE TOM (TT)**.
- You may not use the material for commercial purposes.
- If you remix or adapt the material, you must distribute your contributions under the same license.
- Any modified copy must keep the original resource name `RONNIE_TD_KtwrStyles`. Do not rename it.

See [LICENSE](../LICENSE) for the official terms.
The author's additional statement is in [LICENSE-CUSTOM](../LICENSE-CUSTOM).
Animation and image assets belong to their original authors and are not covered by this license.

---

## Credits & notice

- **Animations**: Ko's Tactical Weapon Reanimations 1.2.0 by **Mr.KobraX** ([LCPDFR page](https://www.lcpdfr.com/downloads/gta5mods/character/54273-kos-tactical-weapon-reanimations/)).
  The animations in this resource were re-packed and re-categorized by **RONNIE TOM (TT)**. They are not the same as the original KTWR pack. All animation rights belong to the original author — follow the terms of the original resource.
- **Image assets**: gameplay screenshots / GIFs in `docs/media/` come from the [LCPDFR page](https://www.lcpdfr.com/downloads/gta5mods/character/54273-kos-tactical-weapon-reanimations/) gallery; the style previews come from the `[Preview]` images inside the original pack. All image rights belong to the original author.
- **Script**: RONNIE TOM (TT).
- **Thanks**: [**Echo911LA - CN**](https://servers.fivem.net/servers/detail/dg3g9a3) for server testing.
- **Notice**: This resource is released for free and may be used on any FiveM server. Please follow the license terms. Modified copies must keep the original name `RONNIE_TD_KtwrStyles`.

**Changelog**: release notes are published on the [Releases](https://github.com/RonnieTom/RONNIE_TD_KtwrStyles/releases) page.

**Translations**: [English](README.en.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [العربية](README.ar.md). All translations live in the `README/` folder. To add a language, translate this README into `README.<lang>.md` in that folder and add it to the language bar at the top.
