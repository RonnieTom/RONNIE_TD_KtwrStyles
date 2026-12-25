# RONNIE_TD_KtwrStyles

<div dir="rtl">

🌐 **اللغة / Language:** [English](README.en.md) | [简体中文](README.zh-CN.md) | [한국어](README.ko.md) | [日本語](README.ja.md) | [Español](README.es.md) | **العربية**

![KTWR · Ko's Tactical Weapon Reanimations](../docs/media/ktwr-banner.png)

> نظام حركات أسلحة لـ FiveM مبني على **Ko's Tactical Weapon Reanimations (KTWR)** — 41 حركة تكتيكية لحمل السلاح،
> يختارها كل لاعب بشكل مستقل، وتُطبَّق تلقائيًا حسب السلاح في اليد وحالة التخفي وحالة الاحتماء.

**الإصدار** 1.0.1 · **المؤلف** RONNIE TOM (TT) · **الترخيص** [CC BY-NC-SA 4.0](../LICENSE)

## المحتويات

- [المعاينة](#المعاينة)
- [التثبيت](#التثبيت)
- [الاستخدام](#الاستخدام)
- [الإعداد](#الإعداد)
- [المحوّلات](#المحوّلات)
- [التصميم المعتمد على الأحداث والمزامنة](#التصميم-المعتمد-على-الأحداث-والمزامنة)
- [هيكل المشروع](#هيكل-المشروع)
- [استكشاف الأخطاء](#استكشاف-الأخطاء)
- [الدعم](#الدعم)
- [الترخيص](#الترخيص)
- [الشكر والتنويه](#الشكر-والتنويه)

---

## المعاينة

### صور متحركة (من صفحة LCPDFR)

| بندقية · تصويب | بندقية · حمل | الجري والسلاح في اليد |
| :---: | :---: | :---: |
| ![معاينة تصويب البندقية](../docs/media/ktwr-preview-rifle-aim-1.gif) | ![معاينة حمل البندقية](../docs/media/ktwr-preview-rifle-aim-2.gif) | ![معاينة الجري والسلاح في اليد](../docs/media/ktwr-preview-run.gif) |

### لقطات (اختيار من أصل 20 في صفحة LCPDFR)

| | | |
| :---: | :---: | :---: |
| ![تصويب البندقية من الاحتماء](../docs/media/lcpdfr-01-rifle-cover.jpg) | ![بندقية تكتيكية](../docs/media/lcpdfr-02-rifle.jpg) | ![حمل المسدس](../docs/media/lcpdfr-03-pistol-torso.jpg) |
| ![تصويب المسدس](../docs/media/lcpdfr-04-pistol-aim.jpg) | ![وضعية البندقية](../docs/media/lcpdfr-05-rifle-stand.jpg) | ![المشي بالبندقية](../docs/media/lcpdfr-06-rifle-walk.jpg) |
| ![مسدس أثناء الاحتماء](../docs/media/lcpdfr-07-pistol-cover.jpg) | ![مسدس ليلًا](../docs/media/lcpdfr-08-pistol-night.jpg) | |

<details>
<summary><b>معاينات الأساليب (11 صورة من صور [Preview] في الحزمة الأصلية)</b></summary>

| | | |
| :---: | :---: | :---: |
| ![مسدس · حركة — Position SUL](../docs/media/styles/pistol-move-sul.jpg) | ![مسدس · حركة — Low Ready](../docs/media/styles/pistol-move-low-ready.jpg) | ![مسدس · حركة — Temple Index](../docs/media/styles/pistol-move-temple-index.jpg) |
| مسدس · حركة — Position SUL | مسدس · حركة — Low Ready | مسدس · حركة — Temple Index |
| ![مسدس · حركة — Chest Ready](../docs/media/styles/pistol-move-chest-ready.jpg) | ![مسدس · احتماء — Position SUL](../docs/media/styles/pistol-cover-sul.jpg) | ![مسدس · تخفٍ — Compressed Ready](../docs/media/styles/pistol-stealth-compressed-ready.jpg) |
| مسدس · حركة — Chest Ready | مسدس · احتماء — Position SUL | مسدس · تخفٍ — Compressed Ready |
| ![بندقية · حركة — Position SUL](../docs/media/styles/rifle-move-sul.jpg) | ![بندقية · حركة — Low Ready](../docs/media/styles/rifle-move-low-ready.jpg) | ![بندقية · حركة — High Port](../docs/media/styles/rifle-move-high-port.jpg) |
| بندقية · حركة — Position SUL | بندقية · حركة — Low Ready | بندقية · حركة — High Port |
| ![بندقية · حركة — Relaxed Cradle](../docs/media/styles/rifle-move-relaxed-cradle.jpg) | ![بندقية · تخفٍ — High Ready](../docs/media/styles/rifle-stealth-high-ready.jpg) | |
| بندقية · حركة — Relaxed Cradle | بندقية · تخفٍ — High Ready | |

</details>

---

## التثبيت

1. ضع مجلد `RONNIE_TD_KtwrStyles` كاملًا داخل `resources/` في الخادم.
2. أضف هذا إلى `server.cfg`:

```cfg
ensure ox_lib
ensure RONNIE_TD_KtwrStyles
```

**المتطلبات**

| العنصر | المتطلب |
| --- | --- |
| اللعبة | GTA V (FiveM) |
| الخادم | FXServer، `lua54 'yes'` |
| مطلوب | [`ox_lib`](https://github.com/overextended/ox_lib) (`lib.onCache` / `lib.notify`) |
| اختياري | المخزون (`ox_inventory` وغيره)، ومكتبات القوائم والإشعارات — راجع [المحوّلات](#المحوّلات) |

- المخزون مثل `ox_inventory` (أو أي مخزون مدعوم آخر) مطلوب فقط لقراءة الأسلحة التي يحملها اللاعب؛ بدونه يعمل المورد في **الوضع المستقل** (عجلة أسلحة GTA V).
- الموارد الأخرى التي تغيّر clipset حركة السلاح (حزم حركات أسلحة أخرى) ستكتب فوق بعضها — أبقِ موردًا واحدًا فقط مفعّلًا.

---

## الاستخدام

| الأمر | الوصف |
| --- | --- |
| `/ktwrstyle` | فتح قائمة وضعيات السلاح |
| `/ktwrdebug` | طباعة الاختيار الحالي وحالة تحميل clipset في F8 |

**Export** (معرّف القائمة الأب اختياري ويُستخدم للرجوع):

```lua
exports.RONNIE_TD_KtwrStyles:openStyleMenu('ox_inventory_settings')
```

**القائمة**

```
وضعية السلاح
├─ الوضعيات الافتراضية     →  مسدس · حركة / بندقية · حركة / مسدس · تخفٍ / بندقية · تخفٍ / مسدس · احتماء
├─ وضعيات حسب السلاح       →  اختر سلاحًا → حركة / تخفٍ / احتماء
└─ إعادة الكل إلى الافتراضي
```

> نصوص اللعبة تأتي بالإنجليزية. لترجمتها عدّل حقول `label` في
> `config/animations/*.lua` و `config/weapons/*.lua`؛ عناوين القوائم ونصوص الإشعارات موجودة في `client/main.lua`.

**قواعد التطبيق**

| الحالة | الأسلوب المستخدم |
| --- | --- |
| مجموعة المسدس (تشمل الصاعق ورذاذ الفلفل والأسلحة المضبوطة الأخرى) | مسدس · حركة / تخفٍ / احتماء |
| مجموعة البندقية (رشاش / بندقية / شوزن / قناصة / رشاش ثقيل وغيرها) | بندقية · حركة / تخفٍ |
| أعزل + تخفٍ | `ktwr_stealth_unarmed` |
| لم يُختر أي أسلوب | الوضع الافتراضي للعبة |
| تخصيص حسب السلاح مقابل التصنيف الافتراضي | التخصيص حسب السلاح هو الأقوى |
| الموت / دخول مركبة | يُمسح تلقائيًا؛ ويُستعاد بعد الظهور / الخروج |

- يُحفظ الاختيار في KVP `ktwr_style_v2` (مع قراءة احتياطية من `ktwr_style_v1` القديم).
- الأسلحة غير المدرجة في `config/weapons/` تُصنَّف حسب مجموعة أسلحة GTA (`GROUP_PISTOL` → مسدس؛ SMG / RIFLE / SHOTGUN / SNIPER / MG / HEAVY → بندقية).

---

## الإعداد

```
config/
├─ init.lua                المفاتيح الرئيسية
├─ weapons/
│  ├─ pistol.lua           أسلحة فئة المسدس
│  └─ rifle.lua            أسلحة فئة البندقية
└─ animations/
   ├─ pistol_move.lua      مسدس · حركة
   ├─ rifle_move.lua       بندقية · حركة
   ├─ pistol_stealth.lua   مسدس · تخفٍ
   ├─ rifle_stealth.lua    بندقية · تخفٍ
   └─ cover.lua            مسدس · احتماء
```

### `config/init.lua`

| الإعداد | الافتراضي | الوصف |
| --- | --- | --- |
| `Config.UseCore` | `true` | **الإعداد الأساسي**: يفعّل الوضعيات الافتراضية (تُختار حسب التصنيف). `false` = استخدام وضعيات السلاح فقط |
| `Config.UseInventory` | `true` | **إعداد المخزون**: `true` يقرأ الأسلحة من المخزون؛ `false` = الوضع المستقل (عجلة أسلحة GTA V) |
| `Config.InventoryProvider` | `'auto'` | محوّل المخزون، راجع [المخزون](#المخزون) |
| `Config.MenuProvider` | `'auto'` | محوّل القوائم، راجع [القوائم](#القوائم) |
| `Config.NotifyProvider` | `'auto'` | محوّل الإشعارات، راجع [الإشعارات](#الإشعارات) |
| `Config.UpdateInterval` | `500` | فاصل فحص التخفي (مللي ثانية)؛ **يعمل فقط أثناء اختيار أسلوب** |
| `Config.UnarmedStealth` | `'ktwr_stealth_unarmed'` | clipset المستخدم للتخفي بدون سلاح |
| `Config.Debug` | `false` | سجلات التصحيح (F8) |

### `config/weapons/`

`pistol.lua` / `rifle.lua`، كل عنصر بالشكل `{ name = 'WEAPON_xxx', label = 'الاسم الظاهر' }`.

- الأسلحة المدرجة في ملف تستخدم مجموعة وضعيات ذلك الملف (مسدس أو بندقية).
- الأسلحة غير المدرجة في أي من الملفين تُصنَّف أثناء التشغيل حسب مجموعة أسلحة GTA.
- لإضافة أسلحة أو تغيير مجموعتها، عدّل هذين الملفين.

```lua
-- config/weapons/pistol.lua
Config.Weapons['pistol'] = {
    { name = 'WEAPON_PISTOL', label = 'Pistol' },
    { name = 'WEAPON_COMBATPISTOL', label = 'Combat Pistol' },
}
```

### `config/animations/`

كل ملف هو تصنيف واحد (`Config.Categories` يتبع ترتيب التحميل في `fxmanifest.lua`):

```lua
Config.Categories[#Config.Categories + 1] = {
    key = 'pistolMove',           -- مفتاح التصنيف
    label = 'Pistol · Movement',  -- نص القائمة
    field = 'move',               -- move / stealth / cover (يُستخدم لتخصيص السلاح)
    styles = {
        { label = 'SUL Stance', clipset = 'ktwr_p_move_positionsul' },
        -- ...
    },
}
```

- لإضافة تصنيف: أنشئ `config/animations/xxx.lua` وأضفه إلى `shared_scripts` في `fxmanifest.lua`.
- يجب أن يطابق `clipset` الأسماء في `data/clip_sets.xml` و `stream/`.

---

## المحوّلات

كل خيارات `Config.*Provider` تقبل `'auto'` (اكتشاف الموارد التي بدأت) أو اسمًا صريحًا. كل استدعاء لمحوّل ملفوف بـ `pcall`، لذلك إذا غابت المكتبة يتم الرجوع بأمان دون كسر المورد.

### المخزون

`Config.InventoryProvider`:

| المزوّد | كيف تُقرأ الأسلحة |
| --- | --- |
| `ox_inventory` | `GetPlayerItems()` + `Items()` |
| `qb-inventory` / `ps-inventory` / `lj-inventory` | `PlayerData.items` في QBCore (`type == 'weapon'`) |
| `qs-inventory` | يجرّب `exports['qs-inventory']:GetPlayerItems()` ثم يرجع إلى QBCore |
| `codem-inventory` | يجرّب التصديرات الشائعة لـ `codem-inventoryv2` / `codem-inventory` ثم QBCore |
| `core_inventory` · `mf-inventory` · `origen_inventory` · `tgiann-inventory` · `jaksam_inventory` · `ak47_inventory` · `nd_inventory` · `one_inventory` · `devix-inventory` | فحص عام للتصديرات (`GetPlayerItems` / `GetPlayerInventory` / `GetInventory` / `GetInventoryItems` / `GetItems` وغيرها) → يرجع إلى QBCore / ESX |
| `esx` | `PlayerData.inventory` في ESX |
| `standalone` | **الوضع المستقل**: بدون مخزون؛ عجلة أسلحة GTA V (`HasPedGotWeapon` يسرد الأسلحة التي يحملها اللاعب) |

**ترتيب الاكتشاف التلقائي**: `ox_inventory` → `qs-inventory` → `qb-inventory` → `ps-inventory` → `lj-inventory` → `codem-inventory` → `core_inventory` → `mf-inventory` → `origen_inventory` → `tgiann-inventory` → `jaksam_inventory` → `ak47_inventory` → `nd_inventory` → `one_inventory` → `devix-inventory` → `es_extended` → `qb-core` → الوضع المستقل.

**الوضع المستقل** (`Config.UseInventory = false`): قائمة الأسلحة في القائمة تأتي من `HasPedGotWeapon` (الأسلحة التي يحملها اللاعب الآن)،
والسلاح في اليد يُحدَّد بـ `GetSelectedPedWeapon` — بدون أي اعتماد على المخزون.

**مخزون مخصص**: أضف عنصرًا إلى جدول `providers` في `client/modules/inventory.lua`:

```lua
['my_inventory'] = {
    detect = 'my_inventory',           -- اسم المورد
    read = function()                  -- يُرجع { { name = 'WEAPON_XXX', label = 'الاسم' }, ... }
        return myExport()
    end,
},
```

### القوائم

`Config.MenuProvider`:

| المزوّد | كيف تُفتح القائمة |
| --- | --- |
| `ox_lib` (افتراضي) | `lib.registerContext` / `lib.showContext` |
| `qb-menu` | `exports['qb-menu']:openMenu({ header, txt, action })` |
| `nh-context` | `TriggerEvent('nh-context:sendMenu', items)` (الخيارات ترجع عبر `params.event`) |
| `esx_context` | `ESX.OpenContext('right', elements, onSelect)` |
| `esx_menu_default` | `ESX.UI.Menu.Open('default', …)` |
| `custom` | عرّف `function Config.CustomMenu(def, show)` في `config/init.lua` واربط مكتبة القوائم الخاصة بك |

تُعرَّف القوائم ببنية context في ox_lib (`id / title / menu / options`) ويحوّلها المحوّل إلى صيغة مكتبة القوائم المختارة.
لربط مكتبة قوائم أخرى، نفّذ `Config.CustomMenu` في `config/init.lua`:

```lua
-- Config.MenuProvider = 'custom'
function Config.CustomMenu(def, show)
    -- def = {
    --     id = 'ktwr_style:main',
    --     title = 'وضعية السلاح',
    --     menu = nil,              -- معرّف القائمة الأب (لزر الرجوع)
    --     options = {
    --         { title = '…', description = '…', icon = '…', arrow = true, onSelect = function() end },
    --     },
    -- }
    MyMenu.open(def, function(id) show(id) end)
end
```

### الإشعارات

`Config.NotifyProvider`:

| المزوّد | الاستدعاء |
| --- | --- |
| `ox_lib` (افتراضي) | `lib.notify({ title, description, type })` |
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
| `none` | بدون إشعارات |

> إذا فشل استدعاء الإشعار، يتم الرجوع إلى `lib.notify`.
> `'auto'` يفحص `okokNotify` → `vms_notify` → `esx_notify` → `mythic_notify` → `brutal_notify` →
> `wasabi_notify` → `pNotify` → `t-notify`، ويستخدم `ox_lib` إذا لم يبدأ أي منها.

---

## التصميم المعتمد على الأحداث والمزامنة

**لا يوجد استطلاع دائم بـ `while true`.** يتم العمل فقط عند حدوث حدث أو تغيّر حالة:

```
onSelect في القائمة
lib.onCache('weapon' | 'ped' | 'vehicle')
مراقب التخفي (يوجد فقط أثناء اختيار أسلوب)
        │
        ▼
   pushResolved()  ← يحسب clipset حسب مجموعة السلاح / التخفي / التخصيص
        │
        ├─ applyResolved(ped, res) محليًا
        └─ TriggerServerEvent('ktwr_style:state', res)
                 │  فحص القائمة البيضاء في server/main.lua
                 ▼
        Player(src).state:set('ktwrResolved', clean, true)
                 │  تُنسخ state bag إلى كل العملاء
                 ▼
        AddStateBagChangeHandler('ktwrResolved') → applyResolved(ped, res)
```

| المحفّز | الآلية |
| --- | --- |
| تبديل السلاح | `lib.onCache('weapon', …)` |
| تغيّر ped / الظهور بعد الموت | `lib.onCache('ped', …)` |
| دخول / مغادرة مركبة | `lib.onCache('vehicle', …)` |
| الاختيار من القائمة | `pushResolved()` داخل `onSelect` |
| اللاعبون الآخرون | `AddStateBagChangeHandler('ktwrResolved', …)` |
| تبديل التخفي | مراقب مؤقت يبدأ عند اختيار أسلوب؛ ويتوقف عند إلغاء الاختيار |
| تحميل clipset | خيط مؤقت `whenLoaded()`؛ ينتهي بعد اكتمال التحميل |
| بدء التشغيل | فحص واحد بـ `GetActivePlayers()` + `pushResolved()` أولي |

- بدون اختيار أسلوب: لا فحص ولا تطبيق.
- المزامنة تستخدم state bag (`ktwrStyle` يحفظ الاختيار، و `ktwrResolved` يحفظ النتيجة المحسوبة) — بدون استطلاع اللاعبين القريبين.
- كل التعديلات على ped تُعاد إلى الأصل في `clearPed` / `onResourceStop`.

---

## هيكل المشروع

```
RONNIE_TD_KtwrStyles/
├─ fxmanifest.lua
├─ LICENSE                     CC BY-NC-SA 4.0
├─ LICENSE-CUSTOM              بيان إضافي من المؤلف
├─ config/
│  ├─ init.lua
│  ├─ weapons/{pistol,rifle}.lua
│  └─ animations/{pistol_move,rifle_move,pistol_stealth,rifle_stealth,cover}.lua
├─ client/
│  ├─ main.lua                 القوائم، الاختيار، الحساب، المزامنة
│  └─ modules/
│     ├─ menu.lua              محوّل القوائم
│     ├─ notify.lua            محوّل الإشعارات
│     └─ inventory.lua         محوّل المخزون
├─ server/
│  ├─ banner.lua               شعار البدء + فحص التحديث
│  └─ main.lua                 الفحص + state bag
├─ data/clip_sets.xml          41 clipset (fwClipSetManager)
├─ stream/                     41 قاموس حركة (ktwr_*.ycd)
├─ docs/media/                 لقطات / صور متحركة (صفحة LCPDFR وحزمة KTWR الأصلية)
├─ README.md                   الإنجليزية (الافتراضي في GitHub)
└─ README/                     ملفات README المترجمة
   ├─ README.en.md             الإنجليزية
   ├─ README.zh-CN.md          简体中文
   ├─ README.ko.md             한국어
   ├─ README.ja.md             日本語
   ├─ README.es.md             Español
   └─ README.ar.md             العربية (هذا الملف)
```

---

## استكشاف الأخطاء

- **فشل تحميل clipset**: تحقق من اكتمال `stream/` و `data/clip_sets.xml`؛ ابحث في F8 عن `[RONNIE_TD_KtwrStyles] clipset failed to load: <name>`.
- **`/ktwrdebug`**: يطبع الاختيار الحالي لكل تصنيف، وما إذا كان كل clipset محمّلًا، والتخصيصات المضبوطة لكل سلاح.
- **لا تُقرأ الأسلحة من المخزون**: تحقق أن `Config.InventoryProvider` يشير إلى المخزون الصحيح؛ يمكنك أيضًا ضبط `Config.UseInventory = false` لاستخدام الوضع المستقل.
- **لا توجد قائمة / إشعارات**: تحقق من `Config.MenuProvider` / `Config.NotifyProvider`؛ يجب أن يكون `ox_lib` في قائمة `ensure`.
- **انهيار عند تبديل الأسلوب**: تأكد أنك تستخدم `stream/` من هذا المستودع (تم جعل تجزئات الحركة فريدة) ولا تخلط ملفات YCD الأصلية.
- **تعديل الإعداد لا يظهر**: `restart RONNIE_TD_KtwrStyles`.
- **سجلات مفصّلة**: عند `Config.Debug = true` يظهر في F8 `clipset loaded` و `switch: A -> B`.

---

## الدعم

إذا واجهت أي مشكلة، يرجى فتح مشكلة على [GitHub](https://github.com/RonnieTom/RONNIE_TD_KtwrStyles/issues). سأرد في أقرب وقت ممكن.

---

## الترخيص

يخضع هذا المستودع للترخيص العام **Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International** (**CC BY-NC-SA 4.0**).

- يمكن مشاركة المادة وتعديلها.
- يجب نسب العمل إلى **RONNIE TOM (TT)**.
- لا يجوز الاستخدام التجاري.
- إذا عدّلت المادة ونشرتها، يجب توزيع مساهمتك تحت الترخيص نفسه.
- يجب أن تحتفظ أي نسخة معدّلة بالاسم الأصلي للمورد `RONNIE_TD_KtwrStyles`. لا تغيّر الاسم.

النص الرسمي في [LICENSE](../LICENSE).
البيان الإضافي للمؤلف موجود في [LICENSE-CUSTOM](../LICENSE-CUSTOM).
مواد الحركة والصور ملك لأصحابها الأصليين، ولا يشملها هذا الترخيص.

---

## الشكر والتنويه

- **الحركات**: Ko's Tactical Weapon Reanimations 1.2.0 للمؤلف **Mr.KobraX** ([صفحة LCPDFR](https://www.lcpdfr.com/downloads/gta5mods/character/54273-kos-tactical-weapon-reanimations/)).
  حركات هذا المورد أعاد **RONNIE TOM (TT)** تغليفها وتصنيفها. وهي ليست مطابقة لحزمة KTWR الأصلية. جميع حقوق الحركات للمؤلف الأصلي — التزم بشروط المورد الأصلي.
- **الصور**: لقطات اللعب والصور المتحركة في `docs/media/` مأخوذة من معرض [صفحة LCPDFR](https://www.lcpdfr.com/downloads/gta5mods/character/54273-kos-tactical-weapon-reanimations/)؛ ومعاينات الأساليب من صور `[Preview]` داخل الحزمة الأصلية. جميع حقوق الصور للمؤلف الأصلي.
- **السكربت**: RONNIE TOM (TT).
- **شكر**: [**Echo911LA - CN**](https://servers.fivem.net/servers/detail/dg3g9a3) على اختبار الخادم.
- **تنويه**: هذا المورد منشور مجانًا ويمكن استخدامه على أي خادم FiveM. التزم بشروط الترخيص. يجب أن تحتفظ النسخ المعدّلة بالاسم الأصلي `RONNIE_TD_KtwrStyles`.

**سجل التغييرات**: ملاحظات الإصدار منشورة في صفحة [Releases](https://github.com/RonnieTom/RONNIE_TD_KtwrStyles/releases).

**ترجمات أخرى**: [English](README.en.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [العربية](README.ar.md). كل الترجمات موجودة في مجلد `README/`. لإضافة لغة، ترجم هذا الملف إلى `README.<lang>.md` داخل ذلك المجلد وأضف الرابط إلى شريط اللغات في الأعلى.

</div>
