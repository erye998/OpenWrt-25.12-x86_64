# OpenWrt 25.12 x86_64 精简自动构建

使用 **GitHub Actions** 从 [OpenWrt 官方源码](https://github.com/openwrt/openwrt) 构建 x86_64 固件，并发布到本仓库的 **Releases**。当前跟踪 `openwrt-25.12` 分支最新的稳定版 tag（创建时为 `v25.12.6`）。

## 一、启用哪些插件

实际编译配置是 [`config/openwrt-25.12-x86_64.config`](config/openwrt-25.12-x86_64.config)。

| # | 插件名 | 作用 | 源码来源 |
| --- | --- | --- | --- |
| 1 | `luci-app-quickstart` | 快速设置 / 首页仪表盘 | kenzok8/openwrt-packages |
| 2 | `luci-app-netdata` | Netdata 实时监控界面 | Lean LuCI `openwrt-25.12` + 官方 netdata 1.33.1 后端 |
| 3 | `luci-app-diskman` | 磁盘 / 分区管理 | Lean LuCI `openwrt-25.12` |
| 4 | `luci-app-store`（iStore） | 应用商店 | LinkEase 官方 `istore` 软件源（含 taskd 等运行依赖） |
| 5 | `luci-app-wrtbwmon` | 实时流量统计界面 | xuanranran/openwrt-package |
| 6 | `luci-app-passwall` | 代理上网（PassWall） | Lean LuCI `openwrt-25.12` |
| 7 | `luci-app-ddns-go` | DDNS-Go 动态域名界面 | kenzok8/openwrt-packages + 后端 `ddns-go` 6.18.2 |
| 8 | `luci-app-dockerman` | Docker 管理界面 | Lean LuCI `openwrt-25.12` + 官方 Docker 后端 |
| 9 | `luci-app-ttyd` | Web 终端 | Lean LuCI `openwrt-25.12` + 官方 ttyd 后端 |
| 10 | `luci-app-udpxy` | UDP 组播转 HTTP 代理界面 | Lean LuCI `openwrt-25.12` + 官方 udpxy 后端 |
| 11 | `luci-app-upnp` | UPnP 端口映射界面 | Lean LuCI `openwrt-25.12` + 官方 miniupnpd 后端 |
| 12 | `luci-app-accesscontrol` | 上网时间访问控制 | Lean LuCI master（旧版 Lua 应用，内置仓库） |
| 13 | `luci-app-wol` | 网络唤醒 | Lean LuCI `openwrt-25.12` + 官方 etherwake 后端 |
| 14 | `luci-app-qemu` | QEMU/KVM 虚拟机管理、创建与运行 | 仓库内置 `custom-packages/luci-app-qemu`（上游 LuCI 应用 v1.1，MIT）+ OpenWrt 官方 QEMU/KVM 后端与 `edk2-ovmf` |

说明：

- 系统必需的 LuCI 基础组件（`luci`、`luci-compat`、`luci-lua-runtime`、`luci-lib-jsonc`、`luci-lib-nixio`、`luci-app-firewall`、`luci-app-package-manager`）以及默认主题 Bootstrap / Argon 会随固件安装，它们不算额外第三方插件。`luci-app-qemu` 是单独启用的虚拟机管理界面（第 14 个插件），其余未列入表中的第三方应用（包括旧的 `luci-app-argon-config`）保持关闭。
- **PassWall 启用 Nftables 透明代理 + Xray + Sing-box 核心**。Sing-box 为 AnyTLS 节点提供核心（要求 ≥ 1.12；软件源当前锁定稳定版 1.14.10）。V2ray-Plugin、Xray-Plugin、Hysteria、ShadowsocksR、NaiveProxy 等其他可选组件保持关闭。
- **简体中文随固件内置**：启用 `CONFIG_LUCI_LANG_zh_Hans=y`，并显式选用 LuCI 基础页面、防火墙、软件包管理及带翻译应用的 `luci-i18n-*-zh-cn` 包（包括 Argon v3 配置页和 QEMU 管理页）；安装的是实际翻译文件，而不只是设置 `luci.main.lang`。构建前会逐项断言这些翻译包被选中。
- **Intel Wi-Fi 与 Wi-Fi 热点功能**：实测路由器无线网卡为 Intel Wireless 3165（PCI `8086:3165`，位于 `0000:03:00.0`），因此固件启用 `kmod-iwlwifi`、`kmod-mac80211`、`kmod-cfg80211` 及必需的 `CONFIG_DRIVER_11AC_SUPPORT` / `11AX` / `11BE` 编译开关；`iwlwifi-firmware-iwl7265d` 提供 3165 所需的 `iwlwifi-7265D` 固件。另选入 `iwlwifi-firmware-iwl7260/iwl7265/iwl3160/iwl3168/iwl8260c/iwl8265/iwl9000/iwl9260/ax101/ax200/ax201/ax210/ax411/be200` 与旧款 Centrino 固件包，覆盖 25.12.6 软件源中全部常见 Intel iwlwifi 网卡。`wpad-basic-mbedtls` 同时提供无线接入点（hostapd）和客户端（wpa_supplicant）能力，配合 `iw`、`iwinfo`、`wifi-scripts`、`wireless-regdb`，刷入后可在 LuCI「网络 → 无线」扫描环境并配置 Wi-Fi。为安全起见不预设开放热点或 Wi-Fi 密码。
- 其他第三方插件（TurboACC、arpbind、poweroff、ramfree 等）**没有启用**。iStore 中未预装的软件可以按需自行安装。
- 旧版全功能 GXNAS 配置保留在 [`config/original-legacy.config`](config/original-legacy.config) 仅供对照；你最初提供的 24.10 时代配置也仅作历史参考，**不参与编译**。
- 部分第三方组件以源码形式内置在 [`custom-packages/`](custom-packages/)，避免从已失效的旧软件源克隆。当前内置：`ddns-go 6.18.2`、`luci-app-quickstart 0.18.0-r1`、`quickstart 0.18.0`、`luci-app-wrtbwmon 2.0.13`、`wrtbwmon 1.2.1-r3`、`luci-app-accesscontrol 1-r11`、`luci-app-qemu`（OpenWrt 25.12 适配）及 `edk2-ovmf` 固件包。
- **Argon v3.2.2（上游最新稳定版）**：完整主题源码放在 [`vendor/argon-v3.2.2`](vendor/argon-v3.2.2)，构建时替换 Lean LuCI 源中仅适配旧 LuCI 的旧主题，保留上游全部设置页、毛玻璃效果与简体中文，并保留上游主题自更新功能。页脚与登录页的可见项目链接指向 [本仓库](https://github.com/erye998/OpenWrt-25.12-x86_64)，上游版权与许可保留；旧版 `luci-app-argon-config` 不再安装。构建日志会打印实际主题的版本、发布号与入口校验。
- **QEMU/KVM**：除 LuCI 管理页外，内核与用户态一并选中 `qemu-x86_64-softmmu`、`qemu-img`、`qemu-bridge-helper`、QEMU SeaBIOS/PXE/UEFI 固件、`edk2-ovmf`（含 UEFI NVRAM 模板）、`kmod-kvm-intel`、`kmod-kvm-amd`、`kmod-tun`、`kmod-vhost-net`、`kmod-vfio-pci` 与 `socat`。工作流在解析配置后逐项断言这些关键项，不只检查界面包。
- **Docker macvlan**：选中原生内核模块 `kmod-macvlan`；即使不装该模块，Docker 自带的 macvlan 驱动仍可回退创建 `macvlan` 网络。
- **PXE/TFTP**：使用 `dnsmasq-full`（替代基础 `dnsmasq`）并启用其 `tftp` 编译选项；该后端与 Lean LuCI 已内置的 PXE/TFTP 设置页配合，未引入额外旧版网页应用。
- **PassWall 监听保护**：内置小型 `passwall-guard` 守护脚本（[`files/usr/libexec/passwall-guard`](files/usr/libexec/passwall-guard)、[`files/etc/init.d/passwall-guard`](files/etc/init.d/passwall-guard)），只在检测到 PassWall 新监听非回环地址时提示并记日志，不自动修改代理节点、路由或防火墙；首次启动启用。
- iStore 及其 `taskd`、`luci-lib-taskd`、`luci-lib-xterm` 由 LinkEase 官方 `istore` 源提供；构建时自动适配 OpenWrt 25.12 的依赖名和版本号格式（`PKG_VERSION` / `PKG_RELEASE`），这是 iStore 在 25.12 上正常生成配置的关键。
- **iStore 简体中文界面**：`luci-app-store 0.2.1-r3` 的 `zh-cn.json` 前端翻译已完整，但数据包只带了把 `istore_vue_lang` 映射为 `zh-cn` 的 `iStore.zh-tw.lmo`，简体中文环境会回退为英文。仓库通过 [`files/usr/lib/lua/luci/i18n/iStore.zh-cn.lmo`](files/usr/lib/lua/luci/i18n/iStore.zh-cn.lmo) 补齐该语言映射，编译时随自定义 rootfs 覆盖层写入固件。

## 二、固件默认设置

- 目标：`x86_64 / generic`，SquashFS combined 镜像，同时输出 UEFI 与 Legacy BIOS 两种启动镜像；内核分区 1024 MiB，rootfs 根文件系统分区 4096 MiB。
- 默认管理地址：`http://192.168.10.1`，用户名 `root`，**默认密码为空**，首次登录后请立刻设置密码。
- 默认语言简体中文（内置中文翻译目录）、时区 `Asia/Shanghai`，默认主题为上游 Argon v3.2.2。
- 主机名 `OpenWrt-25.12`；NTP：阿里云、腾讯云、Apple、微软。
- `conntrack_max=65535`；ttyd 配置为自动以 root 登录（仅适合受信任内网，公网使用请自行修改或关闭）。
- ttyd 管理入口位于 LuCI **系统 → 终端**（也可直接访问 `http://192.168.10.1:7681`），免密 root；请仅在可信内网使用，并建议设置 root 密码后关闭免密登录。
- Wi-Fi：Intel 无线网卡驱动、固件与 AP/客户端组件均内置；首次进入 LuCI **网络 → 无线** 添加或编辑电台并设置 SSID、加密方式与密码后保存应用。
- Netdata 使用官方轻量后端（`/etc/netdata/netdata.conf`、端口 19999），首次启动自动设为开机自启。
- QEMU/KVM 服务默认启用（`/etc/config/qemu` 的 `enabled=1`），但不会预建或自动开机运行任何虚拟机；磁盘默认目录 `/storage/qemu`。请按主机 CPU 使用 Intel VT-x 或 AMD-V，并在 BIOS/UEFI 中开启相应虚拟化选项。
- PXE/TFTP 随 `dnsmasq-full` 提供但**默认关闭**：首启脚本把 `tftp_root` 设为 `/srv/tftp`、`enable_tftp=0`，不设置 `dhcp_boot`，因此不监听 UDP/69、不广播引导文件。固件不附带任何 PXE 引导镜像；自行准备启动文件与持久存储后，在 LuCI「网络 → DHCP 和 DNS → DHCP → PXE/TFTP」开启并配置。
- 没有 GXNAS 品牌、个人 Logo、Liquid 主题或 turboacc 等定制文件。

## 三、发布内容

每次成功构建生成一个独立 Release（tag 形如 `v25.12.6-lean-rYYYYMMDD-HHMMSS`）。**只保留最近一次成功发布的 Release 与其 tag**：新版本完整上传成功后，自动删除更早的 Release 及其 Git 标签；上传失败时不会删除旧 Release，仍可直接下载上一个可用固件。

- `OpenWrt-25.12-x86_64-<时间>-uefi.img.gz`：UEFI 启动镜像（大多数现代主板）
- `OpenWrt-25.12-x86_64-<时间>-bios.img.gz`：Legacy BIOS 启动镜像
- `SHA256SUMS`：两个镜像的 SHA-256 校验值
- `config.buildinfo`、`feeds.buildinfo`、`version.buildinfo`、`config.resolved`、`openwrt-x86-64-generic.manifest`：构建配置、软件源提交、版本、依赖解析后的实际配置和完整软件包清单
- `openwrt-sha256sums.txt`：OpenWrt 原始校验清单

刷写前先校验：`sha256sum -c SHA256SUMS`；解压 `.img.gz` 得到 `.img` 后再写入目标盘。升级前备份配置。

## 四、自动构建规则

| 触发方式 | 行为 |
| --- | --- |
| 每周五定时检查（Cron `23 18 * * 4`：UTC 周四 18:23，即北京时间周五 02:23） | 读取 OpenWrt 最新的 `v25.12.*` 稳定 tag，与本仓库最近一次 Release 中记录的 `<!-- openwrt-upstream: ... -->` 比较；出现更新的稳定版且尚未成功发布时自动编译并发布；版本没有更新则 `should_build=false`，跳过编译和发布 |
| 手动运行 `Build OpenWrt 25.12 x86_64` | 立即按当前上游最新稳定 tag 编译并发布 |
| 推送构建相关文件到 `main` | 立即重新编译并发布（修改 `config/`、`diy_script/`、`custom-packages/`、`files/`、`vendor/` 或 workflow） |

- 自动构建只针对**正式稳定版 tag**（排除 alpha/beta/rc），不会因上游分支每个日常提交而频繁发布。
- 如果某次自动构建失败、该版本还没有产生 Release，则下一次定时检查会继续重试。手动触发与 push 永远直接构建。
- 同一时刻只跑一个完整构建（`concurrency`），不会中途取消正在进行的编译。
- 手动触发：GitHub 网页 **Actions → Build OpenWrt 25.12 x86_64 → Run workflow**，或：

```bash
gh workflow run build.yml --repo erye998/OpenWrt-25.12-x86_64
```

## 五、工作流步骤

1. `check`：查询上游最新稳定 tag、读取最近 Release 的版本标记，决定是否构建。
2. 释放磁盘（移除 .NET/Android/Haskell/CodeQL/Docker 镜像），安装编译依赖，浅克隆官方源码到该 tag。
3. 恢复 `dl` 源码包缓存；执行 [`diy-part1.sh`](diy_script/diy-part1.sh)：修正 x86 `intel-microcode` 并行打包、配置精选软件源、把 [`custom-packages/`](custom-packages/) 复制到 `package/`。
4. `scripts/feeds update -a`；保留官方 `packages` 源的多版本 Go 工具链（默认 Go 1.26，需要 Go 1.27 的 xray-core 等包按依赖选用 `golang1.27/host`，不覆盖官方 `lang/golang`）；自动适配 LinkEase `istore` 源的 Makefile 并安装 `luci-app-store`；用 `vendor/argon-v3.2.2` 替换 Lean LuCI 源里的旧 Argon；`scripts/feeds install -a`。
5. 加载精简 `.config`，执行 [`diy-part2.sh`](diy_script/diy-part2.sh)：LAN 地址、conntrack、ttyd、Argon 默认主题等小改动。
6. 恢复工具链/ccache；`make defconfig` 展开依赖；**断言白名单插件（含新增的 QEMU 管理页）、PassWall 的 Nftables + Xray + Sing-box、各中文翻译包、QEMU/KVM 全套后端与固件、原生 macvlan、`dnsmasq-full` TFTP、Intel iwlwifi 驱动/固件及 11ac/ax/be 开关全部被选中，旧 Argon 配置应用和可选 OUI 等未启用**；`make download` 预下载源码。
7. 清空 `dl/go-mod-cache` 后执行 `make -j$(nproc) V=s` 并行编译：Go 模块每次由 `GOPROXY` 重新下载，不跨构建缓存，避免恢复出不完整的模块目录；编译或失败结束后再次清理该目录，使 `dl` 缓存只保留源码包。日志完整保留；收集 UEFI/BIOS 镜像、生成 `SHA256SUMS` 与构建信息。
8. `softprops/action-gh-release` 创建 Release 并上传全部文件；**仅在该步成功后**删除旧的 Release 及其标签，只保留本次最新成果；最后清理旧 Actions 缓存，尽量把占用控制在约 10 GB。

冷构建需要重新下载工具链和源码、耗时较长（约 2–4 小时，视 GitHub runner 和网络而定）；点击 **Re-run all jobs** 或启用缓存命中后会快一些。构建过程中任何一步失败都不会发布半成品 Release。

依赖与设计来源：[GXNAS/OpenWrt_Build_R25.12_x64_v6.12](https://github.com/gxnas/OpenWrt_Build_R25.12_x64_v6.12)（MIT，见 [`LICENSE`](LICENSE)）、P3TERX Actions 模板、coolsnowwolf/luci、OpenWrt 官方 packages / PassWall / kenzok8 / xuanranran / istore 社区源码（各包版权归原作者所有）。Argon 主题来自 [jerrykuku/luci-theme-argon](https://github.com/jerrykuku/luci-theme-argon) v3.2.2；QEMU 管理页与 OVMF 预置文件来自 OpenWrt LuCI 社区源码，详见各目录中的 README 与 LICENSE。
