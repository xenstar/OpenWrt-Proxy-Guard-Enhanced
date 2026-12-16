<a name="readme-top"></a>

<div align="center">

<img src="docs/assets/banner.svg" alt="Баннер OpenWrt Proxy Guard Enhanced" width="100%" />

<h1 align="center">Расширенная версия OpenWrt Proxy Guard</h1>

Прокси-предохранитель (kill switch) для LuCI в OpenWrt и iStoreOS: ограниченные по времени удержания, аварийный маршрут только для прямых подключений и сохранение проверенного разделения трафика с учётом PassWall.

<h2 align="center">🌐 <a href="README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.fa.md">فارسی</a> · <strong>Русский</strong></h2>

[![][release-shield]][release-link]
[![][download-shield]][release-link]
[![][stars-shield]][stars-link]
[![][forks-shield]][forks-link]
[![][license-shield]][license-link]
[![][openwrt-shield]][openwrt-link]

[Скачать IPK][release-link] · [Отличия в возможностях](#features) · [Быстрый старт](#quick-start) · [Документация](#docs) · [Благодарности](#credits)

</div>

<details>
<summary><kbd>Содержание</kbd></summary>

#### Содержание

- [🎯 Какую задачу это решает](#problem)
- [💡 Почему OpenWrt Proxy Guard Enhanced?](#why)
- [🧩 Отличия в возможностях](#features)
- [🚀 Быстрый старт](#quick-start)
- [🧪 Проверено на роутере](#verified)
- [👥 Кому это подходит](#who)
- [🚧 Ограничения](#limits)
- [📚 Документация](#docs)
- [🤝 Благодарности](#credits)
- [📄 Лицензия](#license)

</details>

<a name="problem"></a>

## 🎯 Какую задачу это решает

Proxy Guard блокирует интернет-трафик выбранных устройств, когда PassWall или PassWall2 выходит из строя. Это предотвращает случайную утечку трафика напрямую. Но во время сбоя возникают две практические проблемы:

- Если восстановление зависает и никогда не завершается, защищённые устройства могут оставаться заблокированными бесконечно.
- Остановка PassWall для обслуживания или смены узла блокирует прямые подключения, например удалённый рабочий стол или SSH, даже если этим адресам прокси никогда не требовался.

OpenWrt Proxy Guard Enhanced добавляет для таких случаев ограниченные удержания и арендуемый маршрут только для прямых подключений. Прокси-трафик и неклассифицированный трафик остаются заблокированными, при изменении конфигурации сохраняется отказобезопасное поведение (fail-closed), а обе новые опции удержания по умолчанию отключены.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="why"></a>

## 💡 Почему OpenWrt Proxy Guard Enhanced?

- **🛡️ Сохраняйте прямые сессии во время сбоя PassWall:** опциональный параметр `passwall_direct_hold` выдаёт аренду защищённым LAN-интерфейсам и пропускает последнее проверенное разделение только для адресов, отнесённых к прямым.
- **🌏 Блокируйте только зарубежные IP во время сбоя PassWall:** опциональный параметр `passwall_foreign_hold` сохраняет доступность проверенных прямых назначений и диапазонов IPv4/IPv6 Китая из установленных файлов PassWall `chnroute`/`chnroute6` во время удержания при сбое, пока остальной трафик остаётся заблокированным.
- **⏱️ Ограничьте время блокировки:** опциональные параметры `fast_hold_enabled` и `fast_hold_seconds` снимают блокировку по достижении заданного лимита, пока новая проверка прокси не пройдёт успешно.
- **🔄 Переживайте остановку и перезапуск PassWall:** изменение собственных таблиц PassWall запускает новую проверку без сброса проверенного разделения, а изменения области Guard и конфигурации PassWall по-прежнему очищают его.
- **🔒 По умолчанию действует fail-closed:** прямое и ограниченное удержания включаются вручную. Прокси-трафик и неклассифицированный трафик во время удержания остаются заблокированными.
- **⬆️ Обновляйтесь без сбоев:** схема политики 4 и схема путей PassWall 3 защищают новые цепочки и наборы при обновлении пакета, а проверки доказательств принимают локальные переходы PassWall только через прокси.
- **📦 Собирайте безопасные IPK:** текстовые файлы пакета нормализуются к LF, чтобы включение `fw4` в OpenWrt не ломалось из-за окончаний строк CRLF.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="features"></a>

## 🧩 Отличия в возможностях

Каждая возможность из этой таблицы есть только в OpenWrt Proxy Guard Enhanced. В основном релизе Proxy Guard 1.0.2 их нет.

| Возможность | Основной Proxy Guard 1.0.2 | OpenWrt Proxy Guard Enhanced | Что делает |
|---|---|---|---|
| Ограниченное удержание восстановления (`fast_hold_enabled`) | ❌ Нет | ✅ Да | Ограничивает время, в течение которого неработающий прокси может блокировать защищённые устройства. По достижении лимита трафик пропускается, пока новая проверка прокси не завершится успешно. |
| Настраиваемый лимит удержания (`fast_hold_seconds`) | ❌ Нет | ✅ Да (по умолчанию 300 с, диапазон 10-86400 с) | Задаёт максимальную длительность удержания для ограниченного удержания восстановления. |
| Удержание только для прямых подключений при сбое (`passwall_direct_hold`) | ❌ Нет | ✅ Да (опционально) | Сохраняет доступность адресов, отнесённых к прямым, во время сбоя PassWall, при этом прокси-трафик и неклассифицированный трафик остаются заблокированными. |
| Удержание только для зарубежных IP при сбое (`passwall_foreign_hold`) | ❌ Нет | ✅ Да (опционально) | Во время удержания при сбое сохраняет доступность проверенных прямых назначений и диапазонов IPv4/IPv6 Китая из установленных файлов PassWall `chnroute` и `chnroute6`, пока остальной перенаправляемый трафик остаётся заблокированным. |
| Аренда интерфейсов для безопасности (`direct_hold_ifaces`) | ❌ Нет | ✅ Да | Продлевает 6-секундную аренду, пока работает Guard; прямое соединение автоматически истекает, если Guard перестаёт продлевать аренду. |
| Сохранение проверенного разделения при остановке/перезапуске PassWall | ❌ Нет (сбрасывает разделение) | ✅ Да | Сохраняет проверенное разделение при изменении нативных таблиц PassWall, если конфигурация PassWall и область Guard не изменились. |
| Раздельные токены области нативных изменений и Guard | ❌ Нет (один токен области) | ✅ Да (`pw-native-change` + `pw-scope-change`) | Перезапуски PassWall сохраняют разделение; изменения области Guard и конфигурации PassWall по-прежнему приводят к отказу в безопасную сторону (fail-closed). |
| Безопасная при обновлении политика удержания | ❌ Нет | ✅ Да (схема политики 4, схема путей 3) | Устанавливает полную политику удержания один раз при обновлении и не включает элементы, открывающие удержание, в отпечаток политики. |
| Поддержка локальных переходов PassWall только через прокси | ❌ Нет | ✅ Да | Проверки доказательств и вердиктов принимают локальные переходы PassWall только через прокси. |
| Управление в LuCI, схема конфигурации, значения по умолчанию и переводы | ❌ Нет | ✅ Да (en/fa/ja/ru/zh-cn) | Включает и документирует опцию прямого удержания в обзоре Proxy Guard. |
| Текстовые файлы IPK с нормализованными окончаниями LF | ❌ Нет (использует окончания строк из рабочей копии) | ✅ Да | Не даёт окончаниям строк CRLF ломать включение `fw4` в OpenWrt. |
| Локальный помощник сборки (`tools/build_local.py`) | ❌ Нет | ✅ Да | Собирает IPK из предварительно скомпилированных каталогов переводов. |
| Добавленные тесты удержания, области действия и наблюдателя | ❌ Нет (только набор тестов upstream) | ✅ Да | Покрывает ограниченное удержание, прямое удержание, сохранение разделения и владение наблюдателем. |

Полный список тестов и результаты проверки на роутере см. в [docs/OUR_CHANGES.md](docs/OUR_CHANGES.md).

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="quick-start"></a>

## 🚀 Быстрый старт

1. Скачайте последний IPK со страницы [GitHub Releases][release-link] или следуйте [руководству по установке](docs/USAGE.en.md).
2. Откройте **Службы > Proxy Guard** в LuCI и завершите работу мастера настройки.
3. Включите нужные возможности:
   - `fast_hold_enabled` и `fast_hold_seconds`, чтобы ограничить слишком долгое удержание.
   - `passwall_direct_hold`, чтобы разрешить прямые подключения, пока PassWall недоступен.
   - `passwall_foreign_hold`, чтобы во время удержания при сбое блокировать только зарубежные IP и сохранять доступность проверенных прямых и китайских внутренних назначений.
4. Нажмите «Сохранить и применить», затем проверьте путь трафика одного клиента, прежде чем полагаться на удержание.

Соберите IPK из этого репозитория:

```bash
python tools/build_local.py
```

Пакет будет сохранён в `dist/luci-app-proxy-guard_1.0.2-7_all.ipk`.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="verified"></a>

## 🧪 Проверено на роутере

| Проверка | Результат |
|---|---|
| Наборы модульных тестов | core 230, fast-config, inventory 30, hold 15, proof 47, verdict 48, PassWall2 verdict 53, fast-state 398, reconcile 83, watcher ownership 32 |
| Удержание при остановленном PassWall | `split4` сохранил 10 правил; решение сообщило `closed=true, preserved=true` |
| Прямой трафик с ПК во время удержания | `https://223.5.5.5` вернул 404 за 0.19 с |
| Прокси-трафик с ПК во время удержания | `https://www.google.com` завершился по таймауту через 3 с |
| Восстановление | PassWall вернулся с 4 процессами xray; Guard достиг состояния `healthy`; итоговая проверка: прямой 404 и прокси 200 |

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="who"></a>

## 👥 Кому это подходит

- Пользователи OpenWrt и iStoreOS с PassWall или PassWall2, которым нужен доступ по удалённому рабочему столу или SSH во время сбоя прокси.
- Пользователи, которым нужен жёсткий предел времени блокировки сети защитой.
- Администраторы, которым нужна модель предохранителя upstream с явным, тестируемым поведением удержания.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="limits"></a>

## 🚧 Ограничения

- Прямое и ограниченное удержания по умолчанию отключены. Включайте их только после проверки области клиентов.
- Защищается только трафик, проходящий через роутер.
- Во время сбоя PassWall DNS может быть недоступен, поскольку прокси и службы DNS остановлены. Проверяйте по IP-адресам или с помощью кэшированного DNS.
- Изменение конфигурации PassWall или области Proxy Guard во время сбоя сбрасывает сохранённое разделение и переводит защиту в режим fail-closed.
- Руководства upstream по защите, настройке и восстановлению по-прежнему применимы.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="docs"></a>

## 📚 Документация

- [Полный список изменений и результатов проверки](docs/OUR_CHANGES.md)
- [Руководство пользователя](docs/USER-GUIDE.en.md)
- [Установка и удаление](docs/USAGE.en.md)
- [Диагностика и восстановление](docs/RECOVERY.en.md)
- [Сборка из исходного кода](docs/BUILDING.en.md)
- [Конфиденциальность](docs/PRIVACY.en.md)
- [Оригинальный Proxy Guard (upstream)](https://github.com/beezcheyenna/Proxy-Guard)

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="credits"></a>

## 🤝 Благодарности

- **[beezcheyenna](https://github.com/beezcheyenna)**: автор оригинального [Proxy Guard](https://github.com/beezcheyenna/Proxy-Guard) и его отказобезопасной модели защиты.
- **[xenstar](https://github.com/xenstar)**: сопровождающий OpenWrt Proxy Guard Enhanced.

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="license"></a>

## 📄 Лицензия

[Лицензия MIT](LICENSE) | [Уведомления третьих сторон](docs/THIRD_PARTY_NOTICES.md) | [Отказ от ответственности](docs/DISCLAIMER.en.md) | [Участие в разработке](CONTRIBUTING.md)


[readme-top]: #readme-top
[back-to-top]: https://img.shields.io/badge/-BACK_TO_TOP-black?style=flat-square
[release-shield]: https://img.shields.io/github/v/release/xenstar/OpenWrt-Proxy-Guard-Enhanced?label=release&labelColor=black&logo=github&color=369eff&style=flat-square
[release-link]: https://github.com/xenstar/OpenWrt-Proxy-Guard-Enhanced/releases
[download-shield]: https://img.shields.io/badge/IPK-1.0.2--7-22c55e?labelColor=black&logo=openwrt&logoColor=white&style=flat-square
[stars-shield]: https://img.shields.io/github/stars/xenstar/OpenWrt-Proxy-Guard-Enhanced?color=ffcb47&labelColor=black&style=flat-square
[stars-link]: https://github.com/xenstar/OpenWrt-Proxy-Guard-Enhanced/stargazers
[forks-shield]: https://img.shields.io/github/forks/xenstar/OpenWrt-Proxy-Guard-Enhanced?color=8ae8ff&labelColor=black&style=flat-square
[forks-link]: https://github.com/xenstar/OpenWrt-Proxy-Guard-Enhanced/forks
[license-shield]: https://img.shields.io/github/license/xenstar/OpenWrt-Proxy-Guard-Enhanced?color=white&labelColor=black&style=flat-square
[license-link]: https://github.com/xenstar/OpenWrt-Proxy-Guard-Enhanced/blob/main/LICENSE
[openwrt-shield]: https://img.shields.io/badge/OpenWrt-23.05%2B-00b5e2?labelColor=black&logo=openwrt&logoColor=white&style=flat-square
[openwrt-link]: https://openwrt.org/
