<a name="readme-top"></a>

<div align="center">

<img src="docs/assets/banner.png" alt="بنر OpenWrt Proxy Guard Enhanced" width="100%" />

<h1 align="center">نسخه تقویت‌شده OpenWrt Proxy Guard</h1>

یک کلید قطع ایمن پراکسی (kill switch) برای LuCI در OpenWrt و iStoreOS، همراه با نگهداشت‌های محدود، مسیر اضطراری فقط-مستقیم در زمان اختلال، و حفظ تفکیک ترافیک تأییدشده به‌صورت سازگار با PassWall.

<h2 align="center" dir="ltr">🌐 <a href="README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <strong>فارسی</strong> · <a href="README.ru.md">Русский</a></h2>

[![][release-shield]][release-link]
[![][download-shield]][release-link]
[![][stars-shield]][stars-link]
[![][forks-shield]][forks-link]
[![][license-shield]][license-link]
[![][openwrt-shield]][openwrt-link]

[دانلود IPK][release-link] · [تفاوت قابلیت‌ها](#features) · [شروع سریع](#quick-start) · [مستندات](#docs) · [اعتبار و قدردانی](#credits)

</div>

<details>
<summary><kbd>فهرست مطالب</kbd></summary>

#### فهرست مطالب

- [🎯 مشکلی که حل می‌کند](#problem)
- [💡 چرا OpenWrt Proxy Guard Enhanced؟](#why)
- [🧩 تفاوت قابلیت‌ها](#features)
- [🚀 شروع سریع](#quick-start)
- [🧪 تأییدشده روی روتر](#verified)
- [👥 این ابزار برای چه کسانی است؟](#who)
- [🚧 محدودیت‌ها](#limits)
- [📚 مستندات](#docs)
- [🤝 اعتبار و قدردانی](#credits)
- [📄 مجوز](#license)

</details>

<a name="problem"></a>

## 🎯 مشکلی که حل می‌کند

Proxy Guard وقتی PassWall یا PassWall2 از کار می‌افتد، ترافیک اینترنت دستگاه‌های انتخاب‌شده را مسدود می‌کند تا از نشت تصادفی ترافیک مستقیم جلوگیری شود. اما همین کار در زمان اختلال دو مشکل عملی ایجاد می‌کند:

- اگر فرایند بازیابی هرگز تمام نشود، دستگاه‌های محافظت‌شده می‌توانند به‌طور نامحدود مسدود بمانند.
- توقف PassWall برای نگهداری یا تغییر گره، اتصال‌های مستقیمی مثل ریموت دسکتاپ یا SSH را هم قطع می‌کند؛ حتی وقتی آن مقصدها هرگز به پراکسی نیاز نداشته‌اند.

OpenWrt Proxy Guard Enhanced برای همین موارد نگهداشت‌های محدود و یک مسیر اجاره‌ای فقط-مستقیم اضافه می‌کند. ترافیک پراکسی و ترافیک طبقه‌بندی‌نشده مسدود می‌مانند، ویرایش پیکربندی همچنان به حالت بسته (fail-closed) می‌رود، و هر دو گزینه جدید نگهداشت به‌صورت پیش‌فرض خاموش‌اند.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="why"></a>

## 💡 چرا OpenWrt Proxy Guard Enhanced؟

- **🛡️ زنده نگه داشتن نشست‌های مستقیم در زمان اختلال PassWall:** گزینه اختیاری `passwall_direct_hold` به رابط‌های LAN محافظت‌شده اجاره زمانی می‌دهد و آخرین تفکیک تأییدشده را فقط برای مقصدهایی اعمال می‌کند که مستقیم طبقه‌بندی شده‌اند.
- **🌏 مسدودسازی فقط IPهای خارجی در زمان اختلال PassWall:** گزینه اختیاری `passwall_foreign_hold` در زمان نگهداشت اختلال، مقصدهای مستقیم تأییدشده و محدوده‌های IPv4/IPv6 چین از فایل‌های نصب‌شده `chnroute`/`chnroute6` در PassWall را در دسترس نگه می‌دارد و سایر ترافیک مسدود می‌ماند.
- **⏱️ محدود کردن مدت مسدودسازی محافظت:** گزینه‌های اختیاری `fast_hold_enabled` و `fast_hold_seconds` در سقف تعیین‌شده شیر اطمینان را باز می‌کنند و ترافیک را آزاد می‌کنند تا پروب تازه پراکسی با موفقیت انجام شود.
- **🔄 عبور سالم از توقف و راه‌اندازی مجدد PassWall:** تغییر جدول‌های بومی PassWall یک بازبینی تازه را فعال می‌کند بدون اینکه تفکیک تأییدشده پاک شود؛ اما تغییر محدوده Guard و ویرایش پیکربندی PassWall همچنان آن را پاک می‌کنند.
- **🔒 پیش‌فرض بسته (fail-closed):** نگهداشت مستقیم و نگهداشت محدود اختیاری‌اند. در زمان نگهداشت، ترافیک پراکسی و ترافیک طبقه‌بندی‌نشده مسدود می‌مانند.
- **⬆️ ارتقای تمیز:** طرح‌واره سیاست 4 و طرح‌واره مسیر PassWall 3 در زمان ارتقای بسته از زنجیره‌ها و مجموعه‌های جدید محافظت می‌کنند، و بررسی‌های اثبات، پرش‌های محلی PassWall فقط-پراکسی را می‌پذیرند.
- **📦 ساخت IPK ایمن:** فایل‌های متنی بسته به LF نرمال‌سازی می‌شوند تا شامل‌سازی `fw4` در OpenWrt به‌خاطر پایان خط‌های CRLF از کار نیفتد.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="features"></a>

## 🧩 تفاوت قابلیت‌ها

همه قابلیت‌های این جدول فقط در OpenWrt Proxy Guard Enhanced وجود دارند. نسخه اصلی Proxy Guard 1.0.2 هیچ‌کدام از آن‌ها را ندارد.

| قابلیت | Proxy Guard اصلی 1.0.2 | OpenWrt Proxy Guard Enhanced | کاری که انجام می‌دهد |
|---|---|---|---|
| نگهداشت محدود بازیابی (`fast_hold_enabled`) | ❌ خیر | ✅ بله | سقف زمانی مسدودسازی دستگاه‌های محافظت‌شده توسط پراکسی خراب را محدود می‌کند. در سقف تعیین‌شده، ترافیک آزاد می‌شود تا پروب تازه موفق شود. |
| سقف قابل‌تنظیم نگهداشت (`fast_hold_seconds`) | ❌ خیر | ✅ بله (پیش‌فرض 300 ثانیه، بازه 10-86400 ثانیه) | بیشترین مدت نگهداشت مورد استفاده در نگهداشت محدود بازیابی را تعیین می‌کند. |
| نگهداشت فقط-مستقیم در زمان اختلال (`passwall_direct_hold`) | ❌ خیر | ✅ بله (اختیاری) | در زمان اختلال PassWall مقصدهای مستقیم را در دسترس نگه می‌دارد، در حالی که ترافیک پراکسی و طبقه‌بندی‌نشده مسدود می‌مانند. |
| نگهداشت فقط-خارجی در زمان اختلال (`passwall_foreign_hold`) | ❌ خیر | ✅ بله (اختیاری) | در زمان نگهداشت اختلال، مقصدهای مستقیم تأییدشده و محدوده‌های IPv4/IPv6 چین از فایل‌های نصب‌شده `chnroute` و `chnroute6` در PassWall را در دسترس نگه می‌دارد و سایر ترافیک ارسال‌شده مسدود می‌ماند. |
| ایمنی اجاره‌ای رابط (`direct_hold_ifaces`) | ❌ خیر | ✅ بله | تا زمانی که Guard اجرا می‌شود اجاره 6 ثانیه‌ای را تمدید می‌کند؛ اگر Guard تمدید را متوقف کند، مسیر مستقیم به‌طور خودکار منقضی می‌شود. |
| حفظ تفکیک تأییدشده در توقف/راه‌اندازی مجدد PassWall | ❌ خیر (تفکیک را پاک می‌کند) | ✅ بله | وقتی پیکربندی PassWall و محدوده Guard تغییر نکرده باشند، تفکیک تأییدشده در برابر تغییر جدول‌های بومی PassWall حفظ می‌شود. |
| توکن‌های جداگانه محدوده بومی و Guard | ❌ خیر (یک توکن محدوده) | ✅ بله (`pw-native-change` + `pw-scope-change`) | راه‌اندازی مجدد PassWall تفکیک را حفظ می‌کند؛ تغییر محدوده Guard و ویرایش پیکربندی PassWall همچنان باعث حالت بسته می‌شوند. |
| سیاست نگهداشت ایمن در ارتقا | ❌ خیر | ✅ بله (طرح‌واره سیاست 4، طرح‌واره مسیر 3) | در زمان ارتقا، سیاست کامل نگهداشت را یک‌بار نصب می‌کند و عناصر بازکننده نگهداشت را بیرون از اثر انگشت سیاست نگه می‌دارد. |
| پشتیبانی از پرش محلی PassWall فقط-پراکسی | ❌ خیر | ✅ بله | بررسی‌های اثبات و حکم، پرش‌های محلی PassWall فقط-پراکسی را می‌پذیرند. |
| کنترل LuCI، طرح‌واره پیکربندی، پیش‌فرض‌ها و ترجمه‌ها | ❌ خیر | ✅ بله (en/fa/ja/ru/zh-cn) | گزینه نگهداشت مستقیم را در نمای کلی Proxy Guard فعال و مستند می‌کند. |
| محتوای متنی IPK با پایان خط LF | ❌ خیر (از پایان خط‌های working copy استفاده می‌کند) | ✅ بله | جلوگیری می‌کند از خراب شدن شامل‌سازی `fw4` در OpenWrt به‌خاطر پایان خط‌های CRLF. |
| ابزار کمکی ساخت محلی (`tools/build_local.py`) | ❌ خیر | ✅ بله | با استفاده از کاتالوگ‌های ترجمه از پیش کامپایل‌شده یک IPK می‌سازد. |
| تست‌های افزوده‌شده برای نگهداشت، محدوده و ناظر | ❌ خیر (فقط مجموعه تست بالادستی) | ✅ بله | نگهداشت محدود، نگهداشت مستقیم، حفظ تفکیک و مالکیت ناظر را پوشش می‌دهد. |

فهرست کامل تست‌ها و نتایج تأیید روی روتر را در [docs/OUR_CHANGES.md](docs/OUR_CHANGES.md) ببینید.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="quick-start"></a>

## 🚀 شروع سریع

1. آخرین IPK را از [GitHub Releases][release-link] دانلود کنید یا [راهنمای نصب](docs/USAGE.en.md) را دنبال کنید.
2. در LuCI به **سرویس‌ها > Proxy Guard** بروید و ویزارد راه‌اندازی را کامل کنید.
3. قابلیت‌های مورد نیاز را فعال کنید:
   - `fast_hold_enabled` و `fast_hold_seconds` برای محدود کردن نگهداشت طولانی.
   - `passwall_direct_hold` برای اجازه دادن به مقصدهای مستقیم در زمانی که PassWall در دسترس نیست.
   - `passwall_foreign_hold` برای مسدود کردن فقط IPهای خارجی در زمان نگهداشت اختلال و در دسترس نگه داشتن مقصدهای مستقیم تأییدشده و داخلی چین.
4. ذخیره و اعمال کنید، سپس پیش از تکیه بر نگهداشت، مسیر ترافیک یک کلاینت را بررسی کنید.

IPK را از همین مخزن بسازید:

```bash
python tools/build_local.py
```

بسته در مسیر `dist/luci-app-proxy-guard_1.0.2-4_all.ipk` ساخته می‌شود.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="verified"></a>

## 🧪 تأییدشده روی روتر

| بررسی | نتیجه |
|---|---|
| مجموعه‌های تست واحد | core 230، fast-config، inventory 30، hold 15، proof 47، verdict 48، PassWall2 verdict 53، fast-state 398، reconcile 83، watcher ownership 32 |
| نگهداشت هنگام توقف PassWall | `split4` 10 قانون را نگه داشت؛ تصمیم `closed=true, preserved=true` را گزارش کرد |
| ترافیک مستقیم از رایانه در زمان نگهداشت | `https://223.5.5.5` در 0.19 ثانیه 404 برگرداند |
| ترافیک پراکسی از رایانه در زمان نگهداشت | `https://www.google.com` پس از 3 ثانیه تایم‌اوت شد |
| بازیابی | PassWall با 4 فرایند xray برگشت؛ Guard به `healthy` رسید؛ نتیجه نهایی: مستقیم 404 و پراکسی 200 |

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="who"></a>

## 👥 این ابزار برای چه کسانی است؟

- کاربران OpenWrt و iStoreOS که PassWall یا PassWall2 اجرا می‌کنند و می‌خواهند دسترسی ریموت دسکتاپ یا SSH در زمان اختلال پراکسی حفظ شود.
- کاربرانی که می‌خواهند سقف سختی برای مدت مسدودسازی شبکه توسط محافظت داشته باشند.
- اپراتورهایی که مدل کلید قطع پروژه بالادستی را با رفتار نگهداشت صریح و قابل‌آزمون می‌خواهند.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="limits"></a>

## 🚧 محدودیت‌ها

- نگهداشت مستقیم و نگهداشت محدود به‌صورت پیش‌فرض خاموش‌اند. آن‌ها را فقط پس از بررسی محدوده کلاینت‌هایتان روشن کنید.
- فقط ترافیکی که از روتر عبور می‌کند محافظت می‌شود.
- در زمان اختلال PassWall ممکن است DNS در دسترس نباشد، چون سرویس‌های پراکسی و DNS متوقف شده‌اند. با IPهای عددی یا DNS کش‌شده آزمایش کنید.
- ویرایش پیکربندی PassWall یا محدوده Proxy Guard در زمان اختلال، تفکیک حفظ‌شده را پاک می‌کند و محافظت را به حالت بسته (fail-closed) می‌برد.
- راهنماهای محافظت، راه‌اندازی و بازیابی پروژه بالادستی همچنان معتبرند.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="docs"></a>

## 📚 مستندات

- [فهرست کامل تغییرات و نتایج تأیید](docs/OUR_CHANGES.md)
- [راهنمای کاربر](docs/USER-GUIDE.en.md)
- [نصب و حذف](docs/USAGE.en.md)
- [عیب‌یابی و بازیابی](docs/RECOVERY.en.md)
- [ساخت از سورس](docs/BUILDING.en.md)
- [حریم خصوصی](docs/PRIVACY.en.md)
- [Proxy Guard بالادستی](https://github.com/beezcheyenna/Proxy-Guard)

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="credits"></a>

## 🤝 اعتبار و قدردانی

- **[beezcheyenna](https://github.com/beezcheyenna)**: نویسنده [Proxy Guard](https://github.com/beezcheyenna/Proxy-Guard) اصلی و مدل محافظت fail-closed آن.
- **[xenstar](https://github.com/xenstar)**: نگهدارنده OpenWrt Proxy Guard Enhanced.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="license"></a>

## 📄 مجوز

[مجوز MIT](LICENSE) | [اعلان‌های شخص ثالث](docs/THIRD_PARTY_NOTICES.md) | [سلب مسئولیت](docs/DISCLAIMER.en.md) | [مشارکت](CONTRIBUTING.md)


[readme-top]: #readme-top
[back-to-top]: https://img.shields.io/badge/-BACK_TO_TOP-black?style=flat-square
[release-shield]: https://img.shields.io/github/v/release/xenstar/OpenWrt-Proxy-Guard-Enhanced?label=release&labelColor=black&logo=github&color=369eff&style=flat-square
[release-link]: https://github.com/xenstar/OpenWrt-Proxy-Guard-Enhanced/releases
[download-shield]: https://img.shields.io/badge/IPK-1.0.2--4-22c55e?labelColor=black&logo=openwrt&logoColor=white&style=flat-square
[stars-shield]: https://img.shields.io/github/stars/xenstar/OpenWrt-Proxy-Guard-Enhanced?color=ffcb47&labelColor=black&style=flat-square
[stars-link]: https://github.com/xenstar/OpenWrt-Proxy-Guard-Enhanced/stargazers
[forks-shield]: https://img.shields.io/github/forks/xenstar/OpenWrt-Proxy-Guard-Enhanced?color=8ae8ff&labelColor=black&style=flat-square
[forks-link]: https://github.com/xenstar/OpenWrt-Proxy-Guard-Enhanced/forks
[license-shield]: https://img.shields.io/github/license/xenstar/OpenWrt-Proxy-Guard-Enhanced?color=white&labelColor=black&style=flat-square
[license-link]: https://github.com/xenstar/OpenWrt-Proxy-Guard-Enhanced/blob/main/LICENSE
[openwrt-shield]: https://img.shields.io/badge/OpenWrt-23.05%2B-00b5e2?labelColor=black&logo=openwrt&logoColor=white&style=flat-square
[openwrt-link]: https://openwrt.org/
