# RONNIE_TD_KtwrStyles

🌐 **언어 / Language:** [English](README.en.md) | [简体中文](README.zh-CN.md) | **한국어** | [日本語](README.ja.md) | [Español](README.es.md) | [العربية](README.ar.md)

![KTWR · Ko's Tactical Weapon Reanimations](../docs/media/ktwr-banner.png)

> **Ko's Tactical Weapon Reanimations (KTWR)** 를 바탕으로 만든 FiveM 무기 애니메이션 시스템입니다.
> 전술 무기 조작 애니메이션 41종을 담고 있으며, 플레이어마다 따로 고를 수 있고
> 손에 든 무기, 은신 상태, 엄폐 상태에 따라 자동으로 적용됩니다.

**버전** 1.0.1 · **제작자** RONNIE TOM (TT) · **라이선스** [CC BY-NC-SA 4.0](../LICENSE)

## 목차

- [미리보기](#미리보기)
- [설치](#설치)
- [사용](#사용)
- [설정](#설정)
- [어댑터](#어댑터)
- [이벤트 기반 설계와 동기화](#이벤트-기반-설계와-동기화)
- [프로젝트 구조](#프로젝트-구조)
- [문제 해결](#문제-해결)
- [지원](#지원)
- [라이선스](#라이선스)
- [크레딧 및 안내](#크레딧-및-안내)

---

## 미리보기

### GIF (LCPDFR 페이지)

| 소총 · 조준 | 소총 · 휴대 | 무기를 들고 달리기 |
| :---: | :---: | :---: |
| ![소총 조준 미리보기](../docs/media/ktwr-preview-rifle-aim-1.gif) | ![소총 휴대 미리보기](../docs/media/ktwr-preview-rifle-aim-2.gif) | ![무기를 들고 달리기 미리보기](../docs/media/ktwr-preview-run.gif) |

### 스크린샷 (LCPDFR 페이지 20장 중 일부)

| | | |
| :---: | :---: | :---: |
| ![엄폐 중 소총 조준](../docs/media/lcpdfr-01-rifle-cover.jpg) | ![전술 소총](../docs/media/lcpdfr-02-rifle.jpg) | ![권총 휴대](../docs/media/lcpdfr-03-pistol-torso.jpg) |
| ![권총 조준](../docs/media/lcpdfr-04-pistol-aim.jpg) | ![소총 자세](../docs/media/lcpdfr-05-rifle-stand.jpg) | ![소총을 들고 걷기](../docs/media/lcpdfr-06-rifle-walk.jpg) |
| ![엄폐 중 권총](../docs/media/lcpdfr-07-pistol-cover.jpg) | ![야간 권총](../docs/media/lcpdfr-08-pistol-night.jpg) | |

<details>
<summary><b>스타일 미리보기 (원본 팩 [Preview] 이미지 11장)</b></summary>

| | | |
| :---: | :---: | :---: |
| ![권총 · 이동 — Position SUL](../docs/media/styles/pistol-move-sul.jpg) | ![권총 · 이동 — Low Ready](../docs/media/styles/pistol-move-low-ready.jpg) | ![권총 · 이동 — Temple Index](../docs/media/styles/pistol-move-temple-index.jpg) |
| 권총 · 이동 — Position SUL | 권총 · 이동 — Low Ready | 권총 · 이동 — Temple Index |
| ![권총 · 이동 — Chest Ready](../docs/media/styles/pistol-move-chest-ready.jpg) | ![권총 · 엄폐 — Position SUL](../docs/media/styles/pistol-cover-sul.jpg) | ![권총 · 은신 — Compressed Ready](../docs/media/styles/pistol-stealth-compressed-ready.jpg) |
| 권총 · 이동 — Chest Ready | 권총 · 엄폐 — Position SUL | 권총 · 은신 — Compressed Ready |
| ![소총 · 이동 — Position SUL](../docs/media/styles/rifle-move-sul.jpg) | ![소총 · 이동 — Low Ready](../docs/media/styles/rifle-move-low-ready.jpg) | ![소총 · 이동 — High Port](../docs/media/styles/rifle-move-high-port.jpg) |
| 소총 · 이동 — Position SUL | 소총 · 이동 — Low Ready | 소총 · 이동 — High Port |
| ![소총 · 이동 — Relaxed Cradle](../docs/media/styles/rifle-move-relaxed-cradle.jpg) | ![소총 · 은신 — High Ready](../docs/media/styles/rifle-stealth-high-ready.jpg) | |
| 소총 · 이동 — Relaxed Cradle | 소총 · 은신 — High Ready | |

</details>

---

## 설치

1. `RONNIE_TD_KtwrStyles` 폴더 전체를 서버의 `resources/` 에 넣습니다.
2. `server.cfg` 에 다음을 추가합니다.

```cfg
ensure ox_lib
ensure RONNIE_TD_KtwrStyles
```

**요구 사항**

| 항목 | 요구 사항 |
| --- | --- |
| 게임 | GTA V (FiveM) |
| 서버 | FXServer, `lua54 'yes'` |
| 필수 | [`ox_lib`](https://github.com/overextended/ox_lib) (`lib.onCache` / `lib.notify`) |
| 선택 | 인벤토리 (`ox_inventory` 등), 메뉴 및 알림 라이브러리 — [어댑터](#어댑터) 참고 |

- `ox_inventory` 같은 인벤토리(또는 지원되는 다른 인벤토리)는 플레이어가 가진 무기를 읽을 때만 필요합니다. 인벤토리가 없어도 **독립 모드**(GTA V 무기 휠)로 동작합니다.
- 무기 이동 clipset을 바꾸는 다른 리소스(다른 무기 애니메이션 팩)와는 서로 덮어씁니다. 하나만 켜 두세요.

---

## 사용

| 명령 | 설명 |
| --- | --- |
| `/ktwrstyle` | 무기 자세 메뉴 열기 |
| `/ktwrdebug` | 현재 선택과 clipset 로드 상태를 F8에 출력 |

**Export** (상위 메뉴 id는 선택 사항이며, 뒤로 가기에 사용됩니다):

```lua
exports.RONNIE_TD_KtwrStyles:openStyleMenu('ox_inventory_settings')
```

**메뉴**

```
무기 자세
├─ 기본 자세           →  권총 · 이동 / 소총 · 이동 / 권총 · 은신 / 소총 · 은신 / 권총 · 엄폐
├─ 무기별 자세         →  무기 선택 → 이동 / 은신 / 엄폐
└─ 모두 기본값으로 되돌리기
```

> 게임 안 문구는 영어로 들어 있습니다. 번역하려면 `config/animations/*.lua` 와
> `config/weapons/*.lua` 의 `label` 을 고치면 됩니다. 메뉴 제목과 알림 문구는 `client/main.lua` 에 있습니다.

**적용 규칙**

| 상황 | 사용되는 스타일 |
| --- | --- |
| 권총 그룹 (테이저, 후추 스프레이 등 설정된 무기 포함) | 권총 · 이동 / 은신 / 엄폐 |
| 소총 그룹 (SMG / 소총 / 샷건 / 저격총 / 기관총 등) | 소총 · 이동 / 은신 |
| 맨손 + 은신 | `ktwr_stealth_unarmed` |
| 스타일을 고르지 않음 | 게임 기본값 |
| 무기별 설정 vs 기본 분류 | 무기별 설정이 우선 |
| 사망 / 차량 탑승 | 자동으로 해제, 리스폰 / 하차 후 복원 |

- 선택은 KVP `ktwr_style_v2` 에 저장됩니다 (예전 `ktwr_style_v1` 도 읽습니다).
- `config/weapons/` 에 없는 무기는 GTA 무기 그룹으로 분류됩니다 (`GROUP_PISTOL` → 권총; SMG / RIFLE / SHOTGUN / SNIPER / MG / HEAVY → 소총).

---

## 설정

```
config/
├─ init.lua                주요 스위치
├─ weapons/
│  ├─ pistol.lua           권총류 무기
│  └─ rifle.lua            소총류 무기
└─ animations/
   ├─ pistol_move.lua      권총 · 이동
   ├─ rifle_move.lua       소총 · 이동
   ├─ pistol_stealth.lua   권총 · 은신
   ├─ rifle_stealth.lua    소총 · 은신
   └─ cover.lua            권총 · 엄폐
```

### `config/init.lua`

| 설정 | 기본값 | 설명 |
| --- | --- | --- |
| `Config.UseCore` | `true` | **핵심 설정**: 기본 자세(분류별 선택)를 켭니다. `false` = 무기별 자세만 사용 |
| `Config.UseInventory` | `true` | **인벤토리 설정**: `true` 이면 인벤토리에서 무기를 읽습니다. `false` = 독립 모드 (GTA V 무기 휠) |
| `Config.InventoryProvider` | `'auto'` | 인벤토리 어댑터, [인벤토리](#인벤토리) 참고 |
| `Config.MenuProvider` | `'auto'` | 메뉴 어댑터, [메뉴](#메뉴) 참고 |
| `Config.NotifyProvider` | `'auto'` | 알림 어댑터, [알림](#알림) 참고 |
| `Config.UpdateInterval` | `500` | 은신 확인 간격(ms). **스타일을 고른 동안에만 동작합니다** |
| `Config.UnarmedStealth` | `'ktwr_stealth_unarmed'` | 맨손 은신에 쓰는 clipset |
| `Config.Debug` | `false` | 디버그 로그 (F8) |

### `config/weapons/`

`pistol.lua` / `rifle.lua`, 각 항목은 `{ name = 'WEAPON_xxx', label = '표시 이름' }` 입니다.

- 파일에 적힌 무기는 그 파일의 자세 그룹(권총 또는 소총)을 사용합니다.
- 두 파일에 없는 무기는 실행 중에 GTA 무기 그룹으로 분류됩니다.
- 무기를 추가하거나 그룹을 바꾸려면 이 두 파일을 수정하세요.

```lua
-- config/weapons/pistol.lua
Config.Weapons['pistol'] = {
    { name = 'WEAPON_PISTOL', label = 'Pistol' },
    { name = 'WEAPON_COMBATPISTOL', label = 'Combat Pistol' },
}
```

### `config/animations/`

파일 하나가 분류 하나입니다 (`Config.Categories` 는 `fxmanifest.lua` 의 로드 순서를 따릅니다):

```lua
Config.Categories[#Config.Categories + 1] = {
    key = 'pistolMove',           -- 분류 키
    label = 'Pistol · Movement',  -- 메뉴 표시
    field = 'move',               -- move / stealth / cover (무기별 설정에 사용)
    styles = {
        { label = 'SUL Stance', clipset = 'ktwr_p_move_positionsul' },
        -- ...
    },
}
```

- 분류를 추가하려면 `config/animations/xxx.lua` 를 만들고 `fxmanifest.lua` 의 `shared_scripts` 에 넣습니다.
- `clipset` 은 `data/clip_sets.xml` 과 `stream/` 의 이름과 같아야 합니다.

---

## 어댑터

모든 `Config.*Provider` 는 `'auto'` (시작된 리소스 자동 감지) 또는 직접 지정한 이름을 받습니다. 모든 어댑터 호출은 `pcall` 로 감싸져 있어서, 라이브러리가 없어도 안전하게 대체되고 리소스가 깨지지 않습니다.

### 인벤토리

`Config.InventoryProvider`:

| Provider | 무기를 읽는 방법 |
| --- | --- |
| `ox_inventory` | `GetPlayerItems()` + `Items()` |
| `qb-inventory` / `ps-inventory` / `lj-inventory` | QBCore `PlayerData.items` (`type == 'weapon'`) |
| `qs-inventory` | `exports['qs-inventory']:GetPlayerItems()` 를 먼저 시도하고, 실패하면 QBCore |
| `codem-inventory` | `codem-inventoryv2` / `codem-inventory` 의 흔한 export를 시도한 뒤 QBCore |
| `core_inventory` · `mf-inventory` · `origen_inventory` · `tgiann-inventory` · `jaksam_inventory` · `ak47_inventory` · `nd_inventory` · `one_inventory` · `devix-inventory` | 일반 export 탐색 (`GetPlayerItems` / `GetPlayerInventory` / `GetInventory` / `GetInventoryItems` / `GetItems` 등) → 실패하면 QBCore / ESX |
| `esx` | ESX `PlayerData.inventory` |
| `standalone` | **독립 모드**: 인벤토리를 읽지 않고 GTA V 무기 휠 사용 (`HasPedGotWeapon` 으로 플레이어가 가진 무기를 나열) |

**자동 감지 순서**: `ox_inventory` → `qs-inventory` → `qb-inventory` → `ps-inventory` → `lj-inventory` → `codem-inventory` → `core_inventory` → `mf-inventory` → `origen_inventory` → `tgiann-inventory` → `jaksam_inventory` → `ak47_inventory` → `nd_inventory` → `one_inventory` → `devix-inventory` → `es_extended` → `qb-core` → 독립 모드.

**독립 모드** (`Config.UseInventory = false`): 메뉴의 무기 목록은 `HasPedGotWeapon` (플레이어가 지금 가진 무기)에서 오고,
손에 든 무기는 `GetSelectedPedWeapon` 으로 확인합니다. 인벤토리에 전혀 의존하지 않습니다.

**커스텀 인벤토리**: `client/modules/inventory.lua` 의 `providers` 표에 항목을 추가합니다:

```lua
['my_inventory'] = {
    detect = 'my_inventory',           -- 리소스 이름
    read = function()                  -- 반환값 { { name = 'WEAPON_XXX', label = '이름' }, ... }
        return myExport()
    end,
},
```

### 메뉴

`Config.MenuProvider`:

| Provider | 메뉴를 여는 방법 |
| --- | --- |
| `ox_lib` (기본) | `lib.registerContext` / `lib.showContext` |
| `qb-menu` | `exports['qb-menu']:openMenu({ header, txt, action })` |
| `nh-context` | `TriggerEvent('nh-context:sendMenu', items)` (옵션은 `params.event` 로 콜백) |
| `esx_context` | `ESX.OpenContext('right', elements, onSelect)` |
| `esx_menu_default` | `ESX.UI.Menu.Open('default', …)` |
| `custom` | `config/init.lua` 에 `function Config.CustomMenu(def, show)` 를 작성해 직접 메뉴 라이브러리를 연결 |

메뉴는 ox_lib context 구조 (`id / title / menu / options`) 로 정의되고, 어댑터가 선택한 메뉴 라이브러리 형식으로 바꿉니다.
다른 메뉴 라이브러리를 연결하려면 `config/init.lua` 에 `Config.CustomMenu` 를 구현하세요:

```lua
-- Config.MenuProvider = 'custom'
function Config.CustomMenu(def, show)
    -- def = {
    --     id = 'ktwr_style:main',
    --     title = '무기 자세',
    --     menu = nil,              -- 상위 메뉴 id (뒤로 가기용)
    --     options = {
    --         { title = '…', description = '…', icon = '…', arrow = true, onSelect = function() end },
    --     },
    -- }
    MyMenu.open(def, function(id) show(id) end)
end
```

### 알림

`Config.NotifyProvider`:

| Provider | 호출 |
| --- | --- |
| `ox_lib` (기본) | `lib.notify({ title, description, type })` |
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
| `none` | 알림 없음 |

> 알림 호출이 실패하면 `lib.notify` 로 돌아갑니다.
> `'auto'` 는 `okokNotify` → `vms_notify` → `esx_notify` → `mythic_notify` → `brutal_notify` →
> `wasabi_notify` → `pNotify` → `t-notify` 순서로 확인하고, 모두 없으면 `ox_lib` 를 사용합니다.

---

## 이벤트 기반 설계와 동기화

**계속 도는 `while true` 폴링은 없습니다.** 이벤트나 상태 변화가 있을 때만 계산하고 적용합니다:

```
메뉴 onSelect
lib.onCache('weapon' | 'ped' | 'vehicle')
은신 감시 (스타일을 고른 동안에만 존재)
        │
        ▼
   pushResolved()  ← 무기 그룹 / 은신 / 무기별 설정으로 clipset 계산
        │
        ├─ 로컬에서 applyResolved(ped, res)
        └─ TriggerServerEvent('ktwr_style:state', res)
                 │  server/main.lua 허용 목록 검사
                 ▼
        Player(src).state:set('ktwrResolved', clean, true)
                 │  state bag 을 모든 클라이언트에 복제
                 ▼
        AddStateBagChangeHandler('ktwrResolved') → applyResolved(ped, res)
```

| 발생 지점 | 방식 |
| --- | --- |
| 무기 교체 | `lib.onCache('weapon', …)` |
| ped 변경 / 사망 후 리스폰 | `lib.onCache('ped', …)` |
| 차량 탑승 / 하차 | `lib.onCache('vehicle', …)` |
| 메뉴에서 선택 변경 | `onSelect` 안의 `pushResolved()` |
| 다른 플레이어 | `AddStateBagChangeHandler('ktwrResolved', …)` |
| 은신 전환 | 스타일을 고르면 시작되는 임시 감시, 선택을 취소하면 종료 |
| clipset 로드 | `whenLoaded()` 임시 스레드, 로드가 끝나면 종료 |
| 시작 | 한 번의 `GetActivePlayers()` 검사 + 처음 `pushResolved()` |

- 스타일을 고르지 않으면: 검사도, 적용도 하지 않습니다.
- 동기화는 state bag 을 사용합니다 (`ktwrStyle` 은 선택, `ktwrResolved` 는 계산 결과). 주변 플레이어를 폴링하지 않습니다.
- ped 에 가한 변경은 모두 `clearPed` / `onResourceStop` 에서 원래대로 되돌립니다.

---

## 프로젝트 구조

```
RONNIE_TD_KtwrStyles/
├─ fxmanifest.lua
├─ LICENSE                     CC BY-NC-SA 4.0
├─ LICENSE-CUSTOM              제작자 추가 선언
├─ config/
│  ├─ init.lua
│  ├─ weapons/{pistol,rifle}.lua
│  └─ animations/{pistol_move,rifle_move,pistol_stealth,rifle_stealth,cover}.lua
├─ client/
│  ├─ main.lua                 메뉴, 선택, 계산, 동기화
│  └─ modules/
│     ├─ menu.lua              메뉴 어댑터
│     ├─ notify.lua            알림 어댑터
│     └─ inventory.lua         인벤토리 어댑터
├─ server/
│  ├─ banner.lua               시작 배너 + 업데이트 확인
│  └─ main.lua                 검사 + state bag
├─ data/clip_sets.xml          clipset 41개 (fwClipSetManager)
├─ stream/                     애니메이션 사전 41개 (ktwr_*.ycd)
├─ docs/media/                 스크린샷 / GIF (LCPDFR 페이지와 KTWR 원본 팩)
├─ README.md                   영어 (GitHub 기본)
└─ README/                     번역된 README
   ├─ README.en.md             영어
   ├─ README.zh-CN.md          简体中文
   ├─ README.ko.md             한국어 (이 파일)
   ├─ README.ja.md             日本語
   ├─ README.es.md             Español
   └─ README.ar.md             العربية
```

---

## 문제 해결

- **clipset 로드 실패**: `stream/` 과 `data/clip_sets.xml` 이 완전한지 확인하세요. F8에서 `[RONNIE_TD_KtwrStyles] clipset failed to load: <name>` 을 찾아보세요.
- **`/ktwrdebug`**: 분류별 현재 선택, 각 clipset 로드 여부, 설정된 무기별 덮어쓰기를 출력합니다.
- **인벤토리에서 무기를 읽지 못함**: `Config.InventoryProvider` 가 올바른 인벤토리를 가리키는지 확인하세요. `Config.UseInventory = false` 로 독립 모드를 쓸 수도 있습니다.
- **메뉴 / 알림이 없음**: `Config.MenuProvider` / `Config.NotifyProvider` 를 확인하세요. `ox_lib` 는 `ensure` 목록에 있어야 합니다.
- **스타일을 바꿀 때 충돌**: 이 저장소의 `stream/` (애니메이션 해시를 고유하게 바꿈) 을 쓰는지 확인하고, 원본 YCD 파일과 섞지 마세요.
- **설정을 바꿔도 반영되지 않음**: `restart RONNIE_TD_KtwrStyles`.
- **자세한 로그**: `Config.Debug = true` 이면 F8에 `clipset loaded` 와 `switch: A -> B` 가 출력됩니다.

---

## 지원

문제가 있으면 [GitHub](https://github.com/RonnieTom/RONNIE_TD_KtwrStyles/issues) 에 이슈를 남겨 주세요. 최대한 빨리 답하겠습니다.

---

## 라이선스

이 저장소는 공개 라이선스 **Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International** (**CC BY-NC-SA 4.0**) 을 따릅니다.

- 공유하고 수정할 수 있습니다.
- 제작자 이름 **RONNIE TOM (TT)** 를 표시해야 합니다.
- 상업적으로 사용할 수 없습니다.
- 수정한 내용을 배포할 때는 같은 라이선스를 써야 합니다.
- 수정본도 원래 리소스 이름 `RONNIE_TD_KtwrStyles` 를 유지해야 합니다. 이름을 바꾸면 안 됩니다.

공식 조건은 [LICENSE](../LICENSE) 를 보세요.
제작자의 추가 선언은 [LICENSE-CUSTOM](../LICENSE-CUSTOM) 에 있습니다.
애니메이션과 이미지 소재는 원작자 소유이며, 이 라이선스가 적용되지 않습니다.

---

## 크레딧 및 안내

- **애니메이션**: Ko's Tactical Weapon Reanimations 1.2.0 — 제작자 **Mr.KobraX** ([LCPDFR 페이지](https://www.lcpdfr.com/downloads/gta5mods/character/54273-kos-tactical-weapon-reanimations/)).
  이 리소스의 애니메이션은 **RONNIE TOM (TT)** 가 다시 묶고 다시 분류한 것입니다. 원본 KTWR 팩과 같지 않습니다. 애니메이션 권리는 모두 원작자에게 있습니다. 원본 리소스 이용 조건을 지켜 주세요.
- **이미지 소재**: `docs/media/` 의 게임 스크린샷 / GIF 는 [LCPDFR 페이지](https://www.lcpdfr.com/downloads/gta5mods/character/54273-kos-tactical-weapon-reanimations/) 갤러리에서, 스타일 미리보기는 원본 팩의 `[Preview]` 이미지에서 가져왔습니다. 이미지 권리는 모두 원작자에게 있습니다.
- **스크립트**: RONNIE TOM (TT).
- **감사**: [**Echo911LA - CN**](https://servers.fivem.net/servers/detail/dg3g9a3) 서버 테스트.
- **안내**: 이 리소스는 무료로 배포되며, 어떤 FiveM 서버에서든 사용할 수 있습니다. 라이선스 조건을 지켜 주세요. 수정본도 원래 이름 `RONNIE_TD_KtwrStyles` 를 유지해야 하며, 이름을 바꾸면 안 됩니다.

**변경 기록**: 릴리스 노트는 [Releases](https://github.com/RonnieTom/RONNIE_TD_KtwrStyles/releases) 페이지에 있습니다.

**다른 언어**: [English](README.en.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [العربية](README.ar.md). 모든 번역은 `README/` 폴더에 있습니다. 언어를 추가하려면 이 README 를 그 폴더의 `README.<lang>.md` 로 번역하고, 맨 위 언어 바에 링크를 추가하세요.
