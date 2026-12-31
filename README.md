# Xiaomi 14 (`houji`) GKI 6.1 定制内核双版本仓库（DesireKiss Edition）

专为 **小米 14（`houji` / SM8650 / 澎湃 OS 4 / `6.1.157-android14-11`）** 打造的 GKI 2.0 定制内核仓库，采用**双分支完全隔离架构**维护两个独立版本，内置 **GKI KMI / ABI 零漂移自动门禁**，100% 复用原厂高通/小米闭源驱动模块。

---

## 一、双分支导航（按需选择）

| 分支 | 定位 | 核心架构 | 内核标识示例 | 源码入口 |
| :--- | :--- | :--- | :--- | :--- |
| **`zram`** | **纯净稳态主力版（推荐日用）** | 100% 沿用原厂 ZRAM + Zstd v1.6.0 + 独立 Linux 7.3/7.4 上游补丁 | `6.1.157-android14-11-DesireKiss` | [查看 `zram` 分支](https://github.com/DesireKiss/houji-gki/tree/zram) |
| **`memcomp`** | **满血 Memcomp 实验版** | 同步直压 Memcomp + `LZ4KDS` (SDDC v2 去重) + 免改 `vendor_boot` | `6.1.157-android14-11-DesireKiss-memcomp` | [查看 `memcomp` 分支](https://github.com/DesireKiss/houji-gki/tree/memcomp) |
| **`main`** | **总览与说明** | 仓库文档、使用说明、双工作流入口 | — | 当前分支 |

---

## 二、双版本特性详细对比

| 特性维度 | **`zram` 稳态主力版** | **`memcomp` 满血实验版** |
| :--- | :--- | :--- |
| **内存压缩后端** | 原厂 ZRAM（可随时切 `lz4` / `lzo-rle` / **Zstd v1.6.0**） | **Memcomp 同步直压**（默认 **`lz4kds` SDDC v2 去重**，可选 `lz4kd`/`zstd`/`lz4`） |
| **刷入分区要求** | **仅刷 `boot`**（不动 `init_boot` / `vendor_boot`） | **仅刷 `boot`**（内置 `0032` `-EEXIST` 补丁自动跳过外置 `zram.ko`/`zsmalloc.ko`，**同样不动 `vendor_boot`**） |
| **TCP 拥塞控制（19 种）** | **BBRv3**（默认）+ **Linux 7.4 ROCCET** + 17 种经典算法 | 同左 |
| **队列调度与网络栈** | 开机原生 **`fq`** + `cake` + `fq_codel` + **IP Set 全家桶** + **IPv6 NAT/MASQUERADE** + **TTL/HL** | 同左 |
| **Zstd v1.6.0 回移植** | 内置（`zstd.compression_level`，默认 `1`） | 内置 |
| **Linux 7.3 / 7.4 上游回移** | 5 个完全独立补丁（F2FS/futex/epoll/filemap/COW/swap_state 热路径 + v7.4 稳定修复 + `ROCCET` + `uclamp` 修复） | 全套 `0023`–`0031`（含深度 MGLRU 保护与修复、`zsmalloc` 锁外释放等） |
| **精选轻量性能补丁（4 个）** | F2FS 拥塞超时 `20ms→6ms`、F2FS `DEF_MIN_FSYNC_BLOCKS` `8→20`、ARM64 `clear_page` 16B 对齐、RCU `WQ_UNBOUND` | 同左 |
| **编译与安全保障** | **Clang Full LTO** + 真实 UTC 时间戳 + **GKI ABI 零漂移门禁（0 CRC Drift）** | 同左 |

### 怎么选？
- **求极致省心、长期主力不折腾** → 选 **`zram` 分支**（完全契合澎湃 OS `lmkd` 杀后台逻辑，在 EXKM 等工具中可自由切换 `lz4` / `zstd`）。
- **喜欢尝鲜、重度多后台切换、追求高压缩率与低换入尾延迟** → 选 **`memcomp` 分支**（实测 `lz4kds` 压缩率可达 ~3.25×，且与 `zram` 版均只刷 `boot`，两包可 3 秒无损互刷切换）。

### 全量代码安全审计记录（已修复的 4 项社区补丁隐患）
两个分支均已完成逐行源码审查并修复以下 4 个底层 Bug：
1. **修复 BBRv3 切换拥塞算法必现 Kernel Panic**：为 `tcp_bbr3_stamp_skb()` 等全局 TCP 钩子补齐 `icsk_ca_ops == &tcp_bbr_cong_ops` 严格校验与判空保护，切换 `cubic` / `bbr` / `roccet` 等算法零崩溃。
2. **移除违规内核态裸 NEON `memcmp` 补丁**：剔除在无 `kernel_neon_begin()` 保护下直接读写 `q0~q5` 寄存器的汇编补丁，消除随机闪退、TLS 加密异常与 EL1 FP 异常重启风险。
3. **恢复 `struct netns_ipv4` 100% 原厂 ABI 布局**：删除 BBRv3 补丁中通过 `#ifndef __GENKSYMS__` 藏在 `struct netns_ipv4` 中间的 4 字节无效字段，改为从 `tcp_get_plb_ctx(net)` 读取，杜绝高通闭源 Wi-Fi/5G 模块错位读内存。
4. **移除 BBRv3 强制 SYN ECN 标记**：移除多余的 `TCP_CONG_NEEDS_ECN`，避免在老旧路由器、公共 Wi-Fi 或运营商 NAT 下因 SYN 带 ECN 被丢包导致“假断网”。

---

## 三、使用说明

### 1. 云编译触发（GitHub Actions）
打开本仓库的 **Actions** 页面，左侧已提供两个完全独立的工作流，按需分别触发即可（各自自动检出对应分支源码，互不干扰）：
- **Build ZRAM Edition (DesireKiss)** → 自动编译 `zram` 分支，产出 ZRAM 稳态版 AnyKernel3 刷机包。
- **Build Memcomp Edition (DesireKiss)** → 自动编译 `memcomp` 分支，产出 Memcomp 满血版 AnyKernel3 刷机包与 MGLRU 开机脚本。

> 编译完成后可在对应 Run 页面底部 **Artifacts** 下载产物（外层压缩包需解压一次，取出里面的 `*-AnyKernel3.zip`）；也可直接在仓库 **Releases** 页面下载已发布的成品包。

### 2. 刷入与回滚（仅刷 `boot`，不动 `init_boot` / `vendor_boot`）
> **刷机提示**：首次刷入前请务必备份手机原厂 `boot_a` / `boot_b` 镜像。

1. 将对应版本的 `*-AnyKernel3.zip` 放到手机 `/sdcard/Download/`。
2. 在 **ReKernelFlasher / EX Kernel Manager / Franco Kernel Manager / TWRP** 中直接刷入并重启。
   - 两版 AnyKernel3 脚本均锁定 `BLOCK=boot;` + `split_boot; flash_boot;`，**不会破坏 `init_boot` 中的 KernelSU LKM / Magisk / 隐藏环境，也不会改动 `vendor_boot`**。
3. 建议在手机里同时保留 `zram` 与 `memcomp` 两份 AK3 刷机包，随时 3 秒互刷切换或回滚。

### 3. Memcomp 版推荐配合设置
1. **关闭小米“内存扩展”**：`设置 → 更多设置 → 内存扩展 → 关闭`。
2. **开启 MGLRU（推荐）**：澎湃 OS 默认会在开机后将 MGLRU 设为 `0x0000`。可将 `memcomp` 分支中的 [ksu/95_memcomp_mglru.sh](https://github.com/DesireKiss/houji-gki/blob/memcomp/ksu/95_memcomp_mglru.sh) 放入 `/data/adb/service.d/` 并 `chmod 755`，开机自动启用 `0x0003`（或在 EXKM 里手动开启）。

### 4. 开机验收命令（Root / ADB Shell）
```bash
# 查看内核版本与真实编译时间
uname -a

# 查看拥塞控制（应含 bbr3、roccet 等 19 种）与默认队列调度（fq）
cat /proc/sys/net/ipv4/tcp_congestion_control
cat /proc/sys/net/ipv4/tcp_available_congestion_control
cat /proc/sys/net/core/default_qdisc

# 查看加载模块数（ZRAM 版约 500 个；Memcomp 版约 498 个）
wc -l < /proc/modules

# 【仅 Memcomp 版】查看压缩后端、压缩率、SDDC 去重与 MGLRU 状态
cat /sys/kernel/mm/memcomp/compressor
cat /sys/kernel/mm/memcomp/stat
cat /sys/kernel/mm/memcomp/sddc
cat /sys/kernel/mm/lru_gen/enabled
```

---

## 四、致谢与技术借鉴

本仓库基于以下开源项目与社区开发者的工作整合、适配与改进（内核补丁均遵循 Linux Kernel GPL-2.0 协议）：

- **Google AOSP Common Kernel (`android14-6.1`) & Kleaf**：提供 GKI 2.0 内核源码、Bazel 构建体系与 `abi_gki_aarch64.stg` KMI 规范。
- **Google TCP BBR 团队**（Van Jacobson, Neal Cardwell, Yuchung Cheng 等）：BBRv3 与 TCP PLB 算法原始实现。
- **[nakixii/memcomp](https://github.com/nakixii/memcomp)**：同步内存压缩后端 Memcomp 架构与设计白皮书。
- **[devil966/android-gki-github-actions-ci-github-2](https://github.com/devil966/android-gki-github-actions-ci-github-2)**：参考并采用其面向 Android 6.1.157 的 Memcomp、`LZ4KD/LZ4KDS (SDDC v2)`、Linux 7.3/7.4 回移补丁与 `TCP ROCCET` 移植。
- **[ferstar](https://github.com/ferstar/xiaomi_xaga_kernel)** 与 **Meta Zstd 团队**：参考并交叉核验 `lib/zstd` v1.6.0 内核回移植实现。
- **TCP ROCCET 原作者**（Lukas Prause, Tim Füchsel）：专为 5G / 无线大缓冲网络设计的 RTT 导向拥塞控制算法。
- **性能补丁原作者**：Park Ju Hyung、Danny Lin、Jesse Chan、Sultan Alsawaf（`f2fs` 拥塞与 fsync 参数优化、`arm64` `clear_page` 16B 对齐、`rcu` `WQ_UNBOUND`）。
- **[osm0sis/AnyKernel3](https://github.com/osm0sis/AnyKernel3)**：免重打包内核刷写框架。

---

## 五、AI 辅助开发声明

本项目由作者 **DesireKiss** 主导需求规划、方案决策与小米 14 真机刷机验证，并全程借助 **Google Antigravity（Gemini AI 智能体）** 完成工程落地与深度排错，具体包括：

- 小米 14（`houji`）原厂内核配置分析（`/proc/config.gz` 提取、500 模块与 KMI 前缀核验、ADB 真机验收）；
- GitHub Actions + Kleaf 云编译流水线搭建与 **GKI KMI / ABI 零漂移自动门禁** 编写；
- Zstd v1.6.0 补丁针对 AOSP 6.1.157 的上下文重构、AnyKernel3 `boot` 分区锁定，以及免改 `vendor_boot_a` 的 `0032` `-EEXIST` 模块拦截补丁编写；
- 全量补丁安全审计（定位并修复 BBRv3 切算法 Panic、内核态裸 NEON `memcmp`、`struct netns_ipv4` 隐藏 ABI 偏移及强制 SYN ECN 标记）。

两个版本均已在作者本人的 **小米 14（澎湃 OS 4）真机** 上完成实际启动与功能验证；但因系统版本与模块环境存在差异，使用前请做好原厂 `boot` 备份，欢迎在 Issues 中反馈交流。
