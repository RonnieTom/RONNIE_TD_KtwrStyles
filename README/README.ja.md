# RONNIE_TD_KtwrStyles

🌐 **言語 / Language:** [English](README.en.md) | [简体中文](README.zh-CN.md) | [한국어](README.ko.md) | **日本語** | [Español](README.es.md) | [العربية](README.ar.md)

![KTWR · Ko's Tactical Weapon Reanimations](../docs/media/ktwr-banner.png)

> **Ko's Tactical Weapon Reanimations（KTWR）** をベースにした FiveM 用の武器アニメーションシステムです。41 種類の
> 戦術的な武器操作アニメーションを搭載し、プレイヤーごとに個別に選択でき、手にしている武器、ステルス状態、
> カバー状態に応じて自動的に適用されます。

**バージョン** 1.0.1 · **作者** RONNIE TOM (TT) · **ライセンス** [CC BY-NC-SA 4.0](../LICENSE)

## 目次

- [プレビュー](#プレビュー)
- [インストール](#インストール)
- [使い方](#使い方)
- [設定](#設定)
- [アダプター](#アダプター)
- [イベント駆動設計と同期](#イベント駆動設計と同期)
- [プロジェクト構成](#プロジェクト構成)
- [トラブルシューティング](#トラブルシューティング)
- [サポート](#サポート)
- [ライセンス](#ライセンス)
- [クレジットと注意事項](#クレジットと注意事項)

---

## プレビュー

### GIF（LCPDFR ページより）

| ライフル · エイム | ライフル · 構え | 武器を持って走る |
| :---: | :---: | :---: |
| ![ライフル · エイムのプレビュー](../docs/media/ktwr-preview-rifle-aim-1.gif) | ![ライフル · 構えのプレビュー](../docs/media/ktwr-preview-rifle-aim-2.gif) | ![武器を持って走るプレビュー](../docs/media/ktwr-preview-run.gif) |

### スクリーンショット（LCPDFR ページの 20 枚から抜粋）

| | | |
| :---: | :---: | :---: |
| ![カバーからライフルでエイム](../docs/media/lcpdfr-01-rifle-cover.jpg) | ![タクティカルライフル](../docs/media/lcpdfr-02-rifle.jpg) | ![ピストルの構え](../docs/media/lcpdfr-03-pistol-torso.jpg) |
| ![ピストルでエイム](../docs/media/lcpdfr-04-pistol-aim.jpg) | ![ライフルの構え](../docs/media/lcpdfr-05-rifle-stand.jpg) | ![ライフルを持って歩く](../docs/media/lcpdfr-06-rifle-walk.jpg) |
| ![カバー中のピストル](../docs/media/lcpdfr-07-pistol-cover.jpg) | ![夜間のピストル](../docs/media/lcpdfr-08-pistol-night.jpg) | |

<details>
<summary><b>スタイルプレビュー（オリジナルパックの [Preview] 画像から 11 枚）</b></summary>

| | | |
| :---: | :---: | :---: |
| ![ピストル · 移動 — Position SUL](../docs/media/styles/pistol-move-sul.jpg) | ![ピストル · 移動 — Low Ready](../docs/media/styles/pistol-move-low-ready.jpg) | ![ピストル · 移動 — Temple Index](../docs/media/styles/pistol-move-temple-index.jpg) |
| ピストル · 移動 — Position SUL | ピストル · 移動 — Low Ready | ピストル · 移動 — Temple Index |
| ![ピストル · 移動 — Chest Ready](../docs/media/styles/pistol-move-chest-ready.jpg) | ![ピストル · カバー — Position SUL](../docs/media/styles/pistol-cover-sul.jpg) | ![ピストル · ステルス — Compressed Ready](../docs/media/styles/pistol-stealth-compressed-ready.jpg) |
| ピストル · 移動 — Chest Ready | ピストル · カバー — Position SUL | ピストル · ステルス — Compressed Ready |
| ![ライフル · 移動 — Position SUL](../docs/media/styles/rifle-move-sul.jpg) | ![ライフル · 移動 — Low Ready](../docs/media/styles/rifle-move-low-ready.jpg) | ![ライフル · 移動 — High Port](../docs/media/styles/rifle-move-high-port.jpg) |
| ライフル · 移動 — Position SUL | ライフル · 移動 — Low Ready | ライフル · 移動 — High Port |
| ![ライフル · 移動 — Relaxed Cradle](../docs/media/styles/rifle-move-relaxed-cradle.jpg) | ![ライフル · ステルス — High Ready](../docs/media/styles/rifle-stealth-high-ready.jpg) | |
| ライフル · 移動 — Relaxed Cradle | ライフル · ステルス — High Ready | |

</details>

---

## インストール

1. `RONNIE_TD_KtwrStyles` フォルダー全体をサーバーの `resources/` に配置します。
2. `server.cfg` に以下を追加します。

```cfg
ensure ox_lib
ensure RONNIE_TD_KtwrStyles
```

**動作要件**

| 項目 | 要件 |
| --- | --- |
| ゲーム | GTA V（FiveM） |
| サーバー | FXServer、`lua54 'yes'` |
| 必須 | [`ox_lib`](https://github.com/overextended/ox_lib)（`lib.onCache` / `lib.notify`） |
| オプション | インベントリ（`ox_inventory` など）、メニューおよび通知ライブラリ — [アダプター](#アダプター) を参照 |

- `ox_inventory` などのインベントリ（またはその他の対応インベントリ）は、プレイヤーが所持している武器を読み取る場合にのみ必要です。インベントリがなくても、リソースは**スタンドアロンモード**（GTA V の武器ホイール）で動作します。
- 武器の移動用 clipset を変更する他のリソース（他の武器アニメーションパック）は互いに上書きし合います。有効にするのは 1 つだけにしてください。

---

## 使い方

| コマンド | 説明 |
| --- | --- |
| `/ktwrstyle` | 武器の構えメニューを開く |
| `/ktwrdebug` | 現在の選択内容と clipset の読み込み状態を F8 に出力する |

**Export**（親メニュー ID は省略可能で、戻るナビゲーションに使用されます）：

```lua
exports.RONNIE_TD_KtwrStyles:openStyleMenu('ox_inventory_settings')
```

**メニュー**

```
武器の構え
├─ デフォルトの構え       →  ピストル · 移動 / ライフル · 移動 / ピストル · ステルス / ライフル · ステルス / ピストル · カバー
├─ 武器ごとの構え         →  武器を選択 → 移動 / ステルス / カバー
└─ すべてデフォルトに戻す
```

> ゲーム内のラベルは英語で同梱されています。ローカライズするには、`config/animations/*.lua` と
> `config/weapons/*.lua` の `label` フィールドを編集してください。メニューのタイトルと通知文字列は `client/main.lua` にあります。

**適用ルール**

| 状況 | 使用されるスタイル |
| --- | --- |
| ピストル系（スタンガン、催涙スプレー、その他設定済みの武器を含む） | ピストル · 移動 / ステルス / カバー |
| ライフル系（SMG / ライフル / ショットガン / スナイパー / MG など） | ライフル · 移動 / ステルス |
| 素手 + ステルス | `ktwr_stealth_unarmed` |
| スタイル未選択 | ゲームのデフォルト |
| 武器ごとの上書き vs デフォルトカテゴリ | 武器ごとの上書きが優先 |
| 死亡 / 車両への乗車 | 自動的にクリアされ、リスポーン / 降車時に復元 |

- 選択内容は KVP `ktwr_style_v2` に保存されます（旧形式の `ktwr_style_v1` の読み取りにフォールバックします）。
- `config/weapons/` に記載されていない武器は、GTA の武器グループにフォールバックします（`GROUP_PISTOL` → ピストル、SMG / RIFLE / SHOTGUN / SNIPER / MG / HEAVY → ライフル）。

---

## 設定

```
config/
├─ init.lua                メインスイッチ
├─ weapons/
│  ├─ pistol.lua           ピストル系武器
│  └─ rifle.lua            ライフル系武器
└─ animations/
   ├─ pistol_move.lua      ピストル · 移動
   ├─ rifle_move.lua       ライフル · 移動
   ├─ pistol_stealth.lua   ピストル · ステルス
   ├─ rifle_stealth.lua    ライフル · ステルス
   └─ cover.lua            ピストル · カバー
```

### `config/init.lua`

| 設定項目 | デフォルト | 説明 |
| --- | --- | --- |
| `Config.UseCore` | `true` | **コア設定**：デフォルトの構え（カテゴリごとに選択）を有効にします。`false` = 武器ごとの構えのみを使用 |
| `Config.UseInventory` | `true` | **インベントリ設定**：`true` でインベントリから武器を読み取ります。`false` = スタンドアロンモード（GTA V の武器ホイール） |
| `Config.InventoryProvider` | `'auto'` | インベントリアダプター。[インベントリ](#インベントリ) を参照 |
| `Config.MenuProvider` | `'auto'` | メニューアダプター。[メニュー](#メニュー) を参照 |
| `Config.NotifyProvider` | `'auto'` | 通知アダプター。[通知](#通知) を参照 |
| `Config.UpdateInterval` | `500` | ステルス検出の間隔（ms）。**スタイルが選択されている間のみ動作します** |
| `Config.UnarmedStealth` | `'ktwr_stealth_unarmed'` | 素手ステルスで使用する clipset |
| `Config.Debug` | `false` | デバッグログ（F8） |

### `config/weapons/`

`pistol.lua` / `rifle.lua`。各エントリーは `{ name = 'WEAPON_xxx', label = 'Display name' }` の形式です。

- ファイルに記載した武器は、そのファイルの構えグループ（ピストルまたはライフル）を使用します。
- どちらのファイルにも記載されていない武器は、実行時に GTA の武器グループへフォールバックします。
- 武器の追加やグループの変更は、この 2 ファイルを編集してください。

```lua
-- config/weapons/pistol.lua
Config.Weapons['pistol'] = {
    { name = 'WEAPON_PISTOL', label = 'Pistol' },
    { name = 'WEAPON_COMBATPISTOL', label = 'Combat Pistol' },
}
```

### `config/animations/`

各ファイルが 1 つのカテゴリに対応します（`Config.Categories` は `fxmanifest.lua` の読み込み順に従います）：

```lua
Config.Categories[#Config.Categories + 1] = {
    key = 'pistolMove',           -- カテゴリキー
    label = 'Pistol · Movement',  -- メニューラベル
    field = 'move',               -- move / stealth / cover（武器ごとの上書きで使用）
    styles = {
        { label = 'SUL Stance', clipset = 'ktwr_p_move_positionsul' },
        -- ...
    },
}
```

- カテゴリを追加するには、`config/animations/xxx.lua` を作成し、`fxmanifest.lua` の `shared_scripts` に追加します。
- `clipset` は `data/clip_sets.xml` および `stream/` 内の名前と一致している必要があります。

---

## アダプター

すべての `Config.*Provider` オプションは `'auto'`（起動中のリソースを自動検出）または明示的な名前を受け付けます。すべてのアダプター呼び出しは `pcall` でラップされているため、ライブラリが未導入でも安全にフォールバックし、リソースが壊れることはありません。

### インベントリ

`Config.InventoryProvider`：

| プロバイダー | 武器の読み取り方法 |
| --- | --- |
| `ox_inventory` | `GetPlayerItems()` + `Items()` |
| `qb-inventory` / `ps-inventory` / `lj-inventory` | QBCore の `PlayerData.items`（`type == 'weapon'`） |
| `qs-inventory` | `exports['qs-inventory']:GetPlayerItems()` を試し、失敗したら QBCore にフォールバック |
| `codem-inventory` | `codem-inventoryv2` / `codem-inventory` の一般的な export を試し、失敗したら QBCore にフォールバック |
| `core_inventory` · `mf-inventory` · `origen_inventory` · `tgiann-inventory` · `jaksam_inventory` · `ak47_inventory` · `nd_inventory` · `one_inventory` · `devix-inventory` | 汎用的な export の探索（`GetPlayerItems` / `GetPlayerInventory` / `GetInventory` / `GetInventoryItems` / `GetItems` など）→ QBCore / ESX にフォールバック |
| `esx` | ESX の `PlayerData.inventory` |
| `standalone` | **スタンドアロン**：インベントリを使わず、GTA V の武器ホイールを使用（`HasPedGotWeapon` でプレイヤーが所持する武器を列挙） |

**自動検出の順序**：`ox_inventory` → `qs-inventory` → `qb-inventory` → `ps-inventory` → `lj-inventory` → `codem-inventory` → `core_inventory` → `mf-inventory` → `origen_inventory` → `tgiann-inventory` → `jaksam_inventory` → `ak47_inventory` → `nd_inventory` → `one_inventory` → `devix-inventory` → `es_extended` → `qb-core` → スタンドアロン。

**スタンドアロンモード**（`Config.UseInventory = false`）：メニューの武器リストは `HasPedGotWeapon`（プレイヤーが現在所持している武器）から取得し、手に持っている武器は `GetSelectedPedWeapon` で識別します — インベントリへの依存は一切ありません。

**カスタムインベントリ**：`client/modules/inventory.lua` の `providers` テーブルにエントリを追加します：

```lua
['my_inventory'] = {
    detect = 'my_inventory',           -- リソース名
    read = function()                  -- 戻り値: { { name = 'WEAPON_XXX', label = '表示名' }, ... }
        return myExport()
    end,
},
```

### メニュー

`Config.MenuProvider`：

| プロバイダー | メニューの開き方 |
| --- | --- |
| `ox_lib`（デフォルト） | `lib.registerContext` / `lib.showContext` |
| `qb-menu` | `exports['qb-menu']:openMenu({ header, txt, action })` |
| `nh-context` | `TriggerEvent('nh-context:sendMenu', items)`（オプションは `params.event` 経由でコールバック） |
| `esx_context` | `ESX.OpenContext('right', elements, onSelect)` |
| `esx_menu_default` | `ESX.UI.Menu.Open('default', …)` |
| `custom` | `config/init.lua` で `function Config.CustomMenu(def, show)` を定義し、独自のメニューライブラリを接続します |

メニューは ox_lib の context 構造（`id / title / menu / options`）で定義し、アダプターが選択したメニューライブラリの形式に変換します。
別のメニューライブラリを接続するには、`config/init.lua` に `Config.CustomMenu` を実装します：

```lua
-- Config.MenuProvider = 'custom'
function Config.CustomMenu(def, show)
    -- def = {
    --     id = 'ktwr_style:main',
    --     title = '武器の構え',
    --     menu = nil,              -- 親メニュー ID（戻るボタン用）
    --     options = {
    --         { title = '…', description = '…', icon = '…', arrow = true, onSelect = function() end },
    --     },
    -- }
    MyMenu.open(def, function(id) show(id) end)
end
```

### 通知

`Config.NotifyProvider`：

| プロバイダー | 呼び出し |
| --- | --- |
| `ox_lib`（デフォルト） | `lib.notify({ title, description, type })` |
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
| `none` | 通知なし |

> 通知の呼び出しに失敗した場合は、`lib.notify` にフォールバックします。
> `'auto'` は `okokNotify` → `vms_notify` → `esx_notify` → `mythic_notify` → `brutal_notify` →
> `wasabi_notify` → `pNotify` → `t-notify` の順に確認し、いずれも起動していなければ `ox_lib` を使用します。

---

## イベント駆動設計と同期

**常駐する `while true` ポーリングはありません。** 処理はイベントや状態の変化が起きたときだけ実行されます：

```
メニューの onSelect
lib.onCache('weapon' | 'ped' | 'vehicle')
ステルス監視（スタイルが選択されている間のみ存在）
        │
        ▼
   pushResolved()  ← 武器グループ / ステルス / 上書きから clipset を解決
        │
        ├─ ローカルで applyResolved(ped, res)
        └─ TriggerServerEvent('ktwr_style:state', res)
                 │  server/main.lua で許可リストによる検証
                 ▼
        Player(src).state:set('ktwrResolved', clean, true)
                 │  state bag を全クライアントに複製
                 ▼
        AddStateBagChangeHandler('ktwrResolved') → applyResolved(ped, res)
```

| トリガー | 仕組み |
| --- | --- |
| 武器の切り替え | `lib.onCache('weapon', …)` |
| ped の変更 / リスポーン | `lib.onCache('ped', …)` |
| 車両への乗車 / 降車 | `lib.onCache('vehicle', …)` |
| メニューでの選択 | `onSelect` 内の `pushResolved()` |
| 他のプレイヤー | `AddStateBagChangeHandler('ktwrResolved', …)` |
| ステルスの切り替え | スタイル選択時に開始される一時的な監視。選択がなくなると停止 |
| clipset の読み込み | 一時的な `whenLoaded()` スレッド。読み込み完了後に終了 |
| 起動時 | 一度限りの `GetActivePlayers()` スキャン + 初回の `pushResolved()` |

- スタイルが未選択のとき：チェックも適用も行いません。
- 同期には state bag を使用します（`ktwrStyle` に選択内容、`ktwrResolved` に解決結果を保存）。周囲のプレイヤーをポーリングすることはありません。
- ped に加えた変更はすべて `clearPed` / `onResourceStop` でリセットされます。

---

## プロジェクト構成

```
RONNIE_TD_KtwrStyles/
├─ fxmanifest.lua
├─ LICENSE                     CC BY-NC-SA 4.0
├─ LICENSE-CUSTOM              作者の補足声明
├─ config/
│  ├─ init.lua
│  ├─ weapons/{pistol,rifle}.lua
│  └─ animations/{pistol_move,rifle_move,pistol_stealth,rifle_stealth,cover}.lua
├─ client/
│  ├─ main.lua                 メニュー、選択、解決、同期
│  └─ modules/
│     ├─ menu.lua              メニューアダプター
│     ├─ notify.lua            通知アダプター
│     └─ inventory.lua         インベントリアダプター
├─ server/
│  ├─ banner.lua               起動バナー + 更新チェック
│  └─ main.lua                 検証 + state bag
├─ data/clip_sets.xml          41 個の clipset（fwClipSetManager）
├─ stream/                     41 個のアニメーションディクショナリ（ktwr_*.ycd）
├─ docs/media/                 スクリーンショット / GIF（LCPDFR ページおよび KTWR オリジナルパック）
├─ README.md                   英語（GitHub のデフォルト）
└─ README/                     各言語の README
   ├─ README.en.md             英語
   ├─ README.zh-CN.md          簡体字中国語
   ├─ README.ko.md             韓国語
   ├─ README.ja.md             日本語（このファイル）
   ├─ README.es.md             スペイン語
   └─ README.ar.md             アラビア語
```

---

## トラブルシューティング

- **clipset の読み込みに失敗する**：`stream/` と `data/clip_sets.xml` が揃っているか確認してください。F8 に `[RONNIE_TD_KtwrStyles] clipset failed to load: <name>` が表示されていないか確認します。
- **`/ktwrdebug`**：カテゴリごとの現在の選択、各 clipset が読み込まれているかどうか、設定済みの武器ごとの上書きを出力します。
- **インベントリから武器が読み取れない**：`Config.InventoryProvider` が正しいインベントリを指しているか確認してください。`Config.UseInventory = false` に設定してスタンドアロンモードを使うこともできます。
- **メニュー / 通知が表示されない**：`Config.MenuProvider` / `Config.NotifyProvider` を確認してください。`ox_lib` が `ensure` リストに含まれている必要があります。
- **スタイルを切り替えるとクラッシュする**：このリポジトリの `stream/`（アニメーションハッシュを一意化済み）を使用しているか確認し、オリジナルの YCD ファイルを混在させないでください。
- **設定の変更が反映されない**：`restart RONNIE_TD_KtwrStyles` を実行してください。
- **詳細ログ**：`Config.Debug = true` にすると、F8 に `clipset loaded` と `switch: A -> B` が出力されます。

---

## サポート

問題があれば、[GitHub](https://github.com/RonnieTom/RONNIE_TD_KtwrStyles/issues) に Issue を送ってください。できるだけ早く返信します。

---

## ライセンス

このリポジトリは、公開ライセンス **Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International**（**CC BY-NC-SA 4.0**）で提供されます。

- 共有および改変ができます。
- 作者名 **RONNIE TOM (TT)** を表示する必要があります。
- 商用利用はできません。
- 改変した場合は、同じライセンスで配布する必要があります。
- 改変版でも元のリソース名 `RONNIE_TD_KtwrStyles` を維持する必要があります。名前の変更はできません。

正式な条件は [LICENSE](../LICENSE) を参照してください。
作者の補足声明は [LICENSE-CUSTOM](../LICENSE-CUSTOM) にあります。
アニメーションと画像素材は原作者に帰属し、このライセンスの対象外です。

---

## クレジットと注意事項

- **アニメーション**：Ko's Tactical Weapon Reanimations 1.2.0（作者：**Mr.KobraX**、[LCPDFR ページ](https://www.lcpdfr.com/downloads/gta5mods/character/54273-kos-tactical-weapon-reanimations/)）。このリソースのアニメーションは **RONNIE TOM (TT)** が再パッケージし、再分類したものです。オリジナルの KTWR パックとは同じではありません。アニメーションの権利はすべて原作者に帰属します。元リソースの利用規約に従ってください。
- **画像素材**：`docs/media/` のゲームプレイスクリーンショット / GIF は [LCPDFR ページ](https://www.lcpdfr.com/downloads/gta5mods/character/54273-kos-tactical-weapon-reanimations/) のギャラリーから、スタイルプレビューはオリジナルパック内の `[Preview]` 画像から引用しています。画像の権利はすべて原作者に帰属します。
- **スクリプト**：RONNIE TOM (TT)。
- **感謝**：[**Echo911LA - CN**](https://servers.fivem.net/servers/detail/dg3g9a3) サーバーでのテスト。
- **注意事項**：本リソースは無料で公開されており、どの FiveM サーバーでも使用できます。ライセンス条件に従ってください。改変版でも元の名前 `RONNIE_TD_KtwrStyles` を維持し、名前を変更しないでください。

**変更履歴**：リリースノートは [Releases](https://github.com/RonnieTom/RONNIE_TD_KtwrStyles/releases) ページで公開されています。

**翻訳**：[English](README.en.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [العربية](README.ar.md)。すべての翻訳は `README/` フォルダにあります。言語を追加するには、この README をそのフォルダ内の `README.<lang>.md` に翻訳し、先頭の言語バーに追加してください。
