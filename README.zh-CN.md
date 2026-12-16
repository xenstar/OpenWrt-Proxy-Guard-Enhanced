<a name="readme-top"></a>

<div align="center">

<img src="docs/assets/banner-zh-CN.png" alt="OpenWrt 代理防护增强版 横幅" width="100%" />

<h1 align="center">OpenWrt 代理防护增强版</h1>

适用于 OpenWrt 和 iStoreOS 的 LuCI 代理断网保护开关（kill switch），支持限时保持、断网期间仅放行直连流量，以及在 PassWall 下安全保留已验证的分流规则。

<h2 align="center">🌐 <a href="README.md">English</a> · <strong>简体中文</strong> · <a href="README.fa.md">فارسی</a> · <a href="README.ru.md">Русский</a></h2>

[![][release-shield]][release-link]
[![][download-shield]][release-link]
[![][stars-shield]][stars-link]
[![][forks-shield]][forks-link]
[![][license-shield]][license-link]
[![][openwrt-shield]][openwrt-link]

[下载 IPK][release-link] · [功能差异](#features) · [快速开始](#quick-start) · [文档](#docs) · [致谢](#credits)

</div>

<details>
<summary><kbd>目录</kbd></summary>

#### 目录

- [🎯 它解决的问题](#problem)
- [💡 为什么选择 OpenWrt 代理防护增强版？](#why)
- [🧩 功能差异](#features)
- [🚀 快速开始](#quick-start)
- [🧪 路由器实测](#verified)
- [👥 适合哪些用户？](#who)
- [🚧 限制](#limits)
- [📚 文档](#docs)
- [🤝 致谢](#credits)
- [📄 许可证](#license)

</details>

<a name="problem"></a>

## 🎯 它解决的问题

当 PassWall 或 PassWall2 发生故障时，Proxy Guard 会阻断所选设备的互联网流量，从而防止流量意外直连泄漏。但在断网期间，这也会带来两个实际问题：

- 恢复流程如果一直无法完成，受保护设备可能会被无限期阻断。
- 为了维护或切换节点而停止 PassWall 时，远程桌面或 SSH 等直连连接也会被阻断，即使这些目标根本不需要经过代理。

OpenWrt 代理防护增强版 针对这些情况新增了限时保持和租约式仅直连通道。代理流量和未分类流量仍会被阻断，修改配置仍会进入故障关闭（fail-closed）状态，而且两项保持选项默认均关闭。

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="why"></a>

## 💡 为什么选择 OpenWrt 代理防护增强版？

- **🛡️ 在 PassWall 断网期间保持直连会话：** 可选的 `passwall_direct_hold` 会为受保护的 LAN 接口续租，并仅放行上一次已验证分流中标记为直连的目标。
- **🌏 在 PassWall 断网期间仅阻断境外 IP：** 可选的 `passwall_foreign_hold` 在故障保持期间保持已验证的直连目标，以及 PassWall 已安装的 `chnroute`/`chnroute6` 文件中的中国 IPv4/IPv6 地址段可达，同时继续阻断其余流量。
- **⏱️ 限制保护机制的最长阻断时间：** 可选的 `fast_hold_enabled` 和 `fast_hold_seconds` 会在达到配置上限时释放流量（相当于打开安全阀），直到新的代理探测通过。
- **🔄 挺过 PassWall 停止和重启：** PassWall 原生表变更会触发重新审计，但不会清空已验证的分流；Guard 作用域变更和 PassWall 配置修改仍会清空分流。
- **🔒 默认保持故障关闭（fail-closed）：** 直连保持和限时保持均为可选功能。保持期间，代理流量和未分类流量仍会被阻断。
- **⬆️ 平滑升级：** 策略架构 4（policy schema 4）和 PassWall 路径架构 3（path schema 3）会在软件包升级时保护新增的链和集合，证明检查也接受仅含代理的本地 PassWall 跳转。
- **📦 构建安全的 IPK：** 软件包文本文件统一规范为 LF 换行，避免 CRLF 行尾导致 OpenWrt 的 `fw4` include 失败。

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="features"></a>

## 🧩 功能差异

下表中的每项功能都仅存在于 OpenWrt 代理防护增强版 中，原版 Proxy Guard 1.0.2 不包含其中任何一项。

| 功能 | 原版 Proxy Guard 1.0.2 | OpenWrt 代理防护增强版 | 作用 |
|---|---|---|---|
| 限时恢复保持（`fast_hold_enabled`） | ❌ 不支持 | ✅ 支持 | 限制代理故障时受保护设备被阻断的最长时间。达到上限后会放行流量，直到新的探测成功。 |
| 可配置的保持上限（`fast_hold_seconds`） | ❌ 不支持 | ✅ 支持（默认 300 秒，范围 10-86400 秒） | 设置限时恢复保持使用的最长持续时间。 |
| 断网期间仅直连保持（`passwall_direct_hold`） | ❌ 不支持 | ✅ 支持（可选） | 在 PassWall 断网期间保持标记为直连的目标可达，同时继续阻断代理流量和未分类流量。 |
| 断网期间仅阻断境外 IP（`passwall_foreign_hold`） | ❌ 不支持 | ✅ 支持（可选） | 故障保持期间保持已验证的直连目标，以及 PassWall 已安装的 `chnroute` 和 `chnroute6` 文件中的中国 IPv4/IPv6 地址段可达，同时继续阻断其余转发流量。 |
| 接口租约保护（`direct_hold_ifaces`） | ❌ 不支持 | ✅ 支持 | Guard 运行期间持续续期 6 秒租约；如果 Guard 停止续期，直连通道会自动失效。 |
| 在 PassWall 停止/重启时保留已验证分流 | ❌ 不支持（会清空分流） | ✅ 支持 | 当 PassWall 配置和 Guard 作用域未变化时，PassWall 原生表变更不会清空已验证的分流。 |
| 分离的原生与 Guard 作用域令牌 | ❌ 不支持（单一作用域令牌） | ✅ 支持（`pw-native-change` + `pw-scope-change`） | PassWall 重启会保留分流；Guard 作用域和 PassWall 配置修改仍会故障关闭。 |
| 升级安全的保持策略 | ❌ 不支持 | ✅ 支持（策略架构 4、路径架构 3） | 升级时一次性安装完整的保持策略，并让保持开启相关元素不参与策略指纹计算。 |
| 支持仅代理的本地 PassWall 跳转 | ❌ 不支持 | ✅ 支持 | 证明与判定检查接受仅含代理的本地 PassWall 跳转。 |
| LuCI 控制、配置架构、默认值与翻译 | ❌ 不支持 | ✅ 支持（en/fa/ja/ru/zh-cn） | 在 Proxy Guard 概览页中启用并说明直连保持选项。 |
| IPK 文本载荷统一为 LF 换行 | ❌ 不支持（沿用检出时的行尾） | ✅ 支持 | 防止 CRLF 行尾破坏 OpenWrt 上的 `fw4` include。 |
| 本地构建辅助脚本（`tools/build_local.py`） | ❌ 不支持 | ✅ 支持 | 使用预编译的翻译目录构建 IPK。 |
| 新增保持、作用域与监视器测试 | ❌ 不支持（仅上游测试套件） | ✅ 支持 | 覆盖限时保持、直连保持、分流保留和监视器所有权。 |

完整的测试列表和路由器验证结果见 [docs/OUR_CHANGES.md](docs/OUR_CHANGES.md)。

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="quick-start"></a>

## 🚀 快速开始

1. 从 [GitHub Releases][release-link] 下载最新 IPK，或按照[安装指南](docs/USAGE.en.md)操作。
2. 在 LuCI 中打开 **服务 > Proxy Guard**，完成设置向导。
3. 按需启用功能：
   - 使用 `fast_hold_enabled` 和 `fast_hold_seconds` 限制过长的保持时间。
   - 使用 `passwall_direct_hold` 在 PassWall 不可用时允许访问直连目标。
   - 使用 `passwall_foreign_hold` 在故障保持期间仅阻断境外 IP，保持已验证的直连目标和中国国内目标可达。
4. 保存并应用，然后在依赖保持功能前先验证一台客户端的流量走向。

从本仓库构建 IPK：

```bash
python tools/build_local.py
```

软件包会输出到 `dist/luci-app-proxy-guard_1.0.2-4_all.ipk`。

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="verified"></a>

## 🧪 路由器实测

| 检查项 | 结果 |
|---|---|
| 单元测试套件 | core 230、fast-config、inventory 30、hold 15、proof 47、verdict 48、PassWall2 verdict 53、fast-state 398、reconcile 83、watcher ownership 32 |
| PassWall 停止期间的保持 | `split4` 保留了 10 条规则；判定报告 `closed=true, preserved=true` |
| 保持期间来自 PC 的直连流量 | `https://223.5.5.5` 在 0.19 秒内返回 404 |
| 保持期间来自 PC 的代理流量 | `https://www.google.com` 在 3 秒后超时 |
| 恢复 | PassWall 恢复运行，包含 4 个 xray 进程；Guard 进入 `healthy` 状态；最终直连返回 404，代理返回 200 |

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="who"></a>

## 👥 适合哪些用户？

- 运行 PassWall 或 PassWall2，并希望在代理故障期间仍能使用远程桌面或 SSH 的 OpenWrt 和 iStoreOS 用户。
- 希望给保护机制的阻断时间设定硬性上限的用户。
- 希望采用上游断网保护开关模型，同时需要明确且可测试的保持行为的运维人员。

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="limits"></a>

## 🚧 限制

- 直连保持和限时保持默认关闭。请仅在确认客户端作用域后再启用。
- 只有经过路由器的流量才会受到保护。
- PassWall 断网期间 DNS 可能不可用，因为代理和 DNS 服务已停止。请使用纯 IP 地址或已缓存的 DNS 进行测试。
- 断网期间修改 PassWall 配置或 Proxy Guard 作用域会清空已保留的分流，并进入故障关闭状态。
- 上游的防护、安装和恢复指南仍然适用。

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="docs"></a>

## 📚 文档

- [完整变更记录与验证结果](docs/OUR_CHANGES.md)
- [用户指南](docs/USER-GUIDE.en.md)
- [安装与卸载](docs/USAGE.en.md)
- [故障排查与恢复](docs/RECOVERY.en.md)
- [从源码构建](docs/BUILDING.en.md)
- [隐私说明](docs/PRIVACY.en.md)
- [上游 Proxy Guard](https://github.com/beezcheyenna/Proxy-Guard)

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="credits"></a>

## 🤝 致谢

- **[beezcheyenna](https://github.com/beezcheyenna)**: 原版 [Proxy Guard](https://github.com/beezcheyenna/Proxy-Guard) 的作者，也是其故障关闭保护模型的设计者。
- **[xenstar](https://github.com/xenstar)**: OpenWrt 代理防护增强版 的维护者。

<div align="right">

[![][back-to-top]](#readme-top)

</div>

<a name="license"></a>

## 📄 许可证

[MIT 许可证](LICENSE) | [第三方声明](docs/THIRD_PARTY_NOTICES.md) | [免责声明](docs/DISCLAIMER.en.md) | [参与贡献](CONTRIBUTING.md)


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
