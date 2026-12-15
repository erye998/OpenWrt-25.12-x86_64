# OpenWrt 25.12 x86_64 自动构建仓库

使用 **GitHub Actions** 从 [OpenWrt 官方源码](https://github.com/openwrt/openwrt) 编译 x86_64 固件，并自动发布到本仓库的 **Releases**。当前跟踪 `openwrt-25.12` 分支的最新稳定版 tag（截至创建时为 `v25.12.6`）。

> 说明：OpenWrt 官方没有 `25.10` 版本。25.12 是 2025 年发布周期的最新稳定系列，此前最新的是 24.10，因此本项目使用 **25.12**。

## 发布内容

- UEFI 启动镜像：`OpenWrt-25.12-x86_64-<时间>-uefi.img.gz`
- Legacy BIOS 启动镜像：`OpenWrt-25.12-x86_64-<时间>-bios.img.gz`
- `SHA256SUMS`、`config.buildinfo`、`feeds.buildinfo`、`version.buildinfo` 与软件包清单

固件基于 squashfs-combined 镜像，默认管理地址 `http://192.168.18.1`，用户名 `root`，默认密码为空（首次登录后请立即设置密码）。首次启动会自动扩容根分区并初始化主题和插件。

## 自动构建规则

| 触发方式 | 行为 |
| --- | --- |
| 每日定时检查（北京时间约 02:23） | 查询 OpenWrt `v25.12.*` 最新稳定版 tag；与本仓库最近一次 Release 记录的上游版本不同，就自动编译并发布 |
| 手动运行 `Build OpenWrt 25.12 x86_64` 工作流 | 立即按当前上游最新稳定版 tag 编译并发布 |
| 向 `main` 推送构建相关文件 | 立即重新编译并发布 |

自动检测不依赖个人 Token：工作流使用内置 `GITHUB_TOKEN` 查询上游 tag 与本仓库 Release。上一次成功发布的对应上游版本记录在每个 Release 正文开头的隐藏标记中；如果上一次构建失败、没有产生 Release，下一次定时检查会自动重试。

同一时刻只允许一个完整构建，手动运行和定时检查会排队，不会中途取消正在编译的任务。

### 手动触发

在 GitHub 网页的 **Actions → Build OpenWrt 25.12 x86_64 → Run workflow**，或者使用 GitHub CLI：

```bash
gh workflow run build.yml --repo erye998/OpenWrt-25.12-x86_64
```

## 配置说明（请先阅读）

你提供的 [原始配置文件](config/original-legacy.config) 已原样保存在仓库中。它包含约 816 个启用包，带有 `opkg`、`CONFIG_DEFAULT_opkg` 等旧版 24.10 时代的选项和不少第三方插件，与 OpenWrt 25.12 的 `apk` 包管理及新版 feed 不直接兼容；直接拿它编译会因缺失/冲突的软件包失败。

因此实际参与编译的是经 25.12 验证的 [openwrt-25.12-x86_64.config](config/openwrt-25.12-x86_64.config)。它来自 [GXNAS 的 25.12 全功能版](https://github.com/gxnas/OpenWrt_Build_R25.12_x64_v6.12) 并已成功编译过，内置 LuCI、Docker、HomeProxy/PassWall/SSR-Plus/OpenClash/MosDNS、AdGuardHome、iStore、Docker、QEMU、NAS 文件共享、硬盘与网络工具等大量插件。重新构建时以这份配置和 [DIY 脚本](diy_script/) 为准：

- [diy-part1.sh](diy_script/diy-part1.sh)：更新软件源，加入 PassWall、iStore、KMS，克隆 AdGuardHome、Argon、Liquid、Lucky、MosDNS v5、Netdata、OpenAppFilter、OpenClash、TurboACC 等包。
- [diy-part2.sh](diy_script/diy-part2.sh)：设置默认 LAN 为 `192.168.18.1`、conntrack 连接数、ttyd 自动登录、主题与发行标识，修复 netdata 自启及第三方包不符合 apk 规范的版本号。

> 如需把原始配置中的某些插件迁移进 25.12 profile，请逐项确认新版 feed 是否存在对应包并先在分支上测试，不要直接把旧配置覆盖 `.config`。

## 工作流主要步骤

1. 检测上游最新 `v25.12.*` 稳定版 tag，并判断是否需要构建。
2. 释放磁盘空间（移除 .NET、Android、Haskell、CodeQL 与 Docker 镜像）。
3. 安装编译依赖，浅克隆 OpenWrt 源码并检出待构建的版本 tag。
4. 执行软件源与 DIY 脚本，更新/安装 feeds，修复 iStore 的 apk 版本格式。
5. 载入配置，`make defconfig` 解析依赖，预下载源码包。
6. 使用 ccache/工具链缓存并行编译；失败时自动退回单线程以便保留精确错误日志。
7. 整理 UEFI / BIOS 固件、生成 `SHA256SUMS` 与软件复用文件，发布 Release。
8. 清理旧缓存，把 Actions 总缓存控制在约 10 GB 内。

首次冷构建耗时较长（同类全功能配置约 3 小时），之后命中 ccache 和 dl 缓存会明显加快。

## 目录结构

```text
.github/workflows/build.yml        # 检测新版本、编译、发布 Release
config/openwrt-25.12-x86_64.config # 实际编译用的 25.12 配置
config/original-legacy.config      # 你提供的原始配置（仅供参考/迁移）
diy_script/                        # feeds、插件克隆与配置修订脚本
files/                             # 注入到固件的默认设置（中文、NTP、netdata 等）
personal/                          # Argon/Liquid 主题 footer、banner 等资源
LICENSE                            # MIT（保留上游 P3TERX/GXNAS 版权）
```

## 刷写与升级

1. 从 [Releases](../../releases/latest) 下载 UEFI 或 BIOS 镜像及 `SHA256SUMS`。
2. 校验：`sha256sum -c SHA256SUMS`（保留文件名）；然后解压 `.img.gz` 得到 `.img`。
3. 写入 U 盘或磁盘（示例）：`gunzip -c <镜像>.img.gz | sudo dd of=/dev/sdX bs=4M status=progress conv=fsync`，或使用 balenaEtcher / Rufus。
4. 新设备首次启动会自动把根分区扩展到可用空间；升级已有固件前请备份配置。

## 定制

- 修改软件包：编辑 `config/openwrt-25.12-x86_64.config` 后在网页或 CLI 手动触发工作流。
- 修改上游分支或源码：调整工作流顶部 `REPO_BRANCH` 及 tag 检测规则。
- 修改默认 LAN/主题/启动项：编辑 `diy_script/diy-part2.sh` 与 `files/`。
- 想临时跳过“仅新版本才构建”的限制：使用手动触发即可；定时任务始终会比较最新 Release 记录的上游版本。

## 来源与许可

本仓库的工作流与 DIY 脚本改编自 [gxnas/OpenWrt_Build_R25.12_x64_v6.12](https://github.com/gxnas/OpenWrt_Build_R25.12_x64_v6.12)，其许可证为 MIT（原始版权 P3TERX）。固件包含的第三方插件分别遵循各自上游许可证；OpenWrt 是 OpenWrt 项目的商标。
