> 当前分支：**`zram`（纯净稳态 ZRAM 主力版）** ｜ [返回仓库总览 (`main`)](https://github.com/DesireKiss/houji-gki) ｜ [切换到满血 Memcomp 版 (`memcomp`)](https://github.com/DesireKiss/houji-gki/tree/memcomp)

# 小米 14 (houji) GKI 6.1 定制内核（ZRAM 稳态版）

基于 Google AOSP `android14-6.1` GKI 2.0 内核，通过 GitHub Actions + Kleaf (Bazel) 自动编译，内置 **GKI KMI / ABI 零漂移门禁**，100% 复用手机原厂 500 个高通/小米 `.ko` 驱动模块。

## 包含优化特性

- **自定义内核标识 & 真实时间戳**：默认生成 `6.1.157-android14-11-DesireKiss`（严格保留 `android14-11` KMI 前缀），并注入真实 UTC 编译时间替代 1970 零时间戳
- **BBRv3 + ROCCET + 经典拥塞控制全家桶（19 种）**：内置 `bbr3`（含 TCP PLB，默认启用）、Linux 7.4 `roccet`（专为 5G/无线大缓冲优化）、`bbr`、`cubic`、`reno`、`westwood`、`bic`、`htcp`、`hstcp`、`hybla`、`vegas`、`nv`、`scalable`、`lp`、`veno`、`yeah`、`illinois`、`dctcp`、`cdg`
- **开机原生 `fq` 队列 + CAKE**：默认开启 `CONFIG_NET_SCH_DEFAULT=y` + `CONFIG_DEFAULT_FQ=y`（开箱即用 `bbr3 + fq`），并内置 `cake`、`fq_codel`
- **实用网络协议栈增强**：**IP Set 全家桶**、**IPv6 NAT / MASQUERADE**、**Netfilter TTL / HL 修改**、`CONNMARK`、`ADDRTYPE`、`RECENT`、`LOG`
- **Zstd v1.6.0 内核压缩库回移植**：升级 `lib/zstd` 至 v1.6.0，支持 `zstd.compression_level` 动态调整压缩等级（可在工作流开关）
- **5 个独立 Linux 7.3 / 7.4 上游精选稳态与性能补丁**（纯 ZRAM 架构，0 Memcomp 依赖）：
  1. `f2fs` + `futex` 7.3 热路径优化（checkpoint NAT 预读、缓存覆盖写快路径、`futex_hashmask`）
  2. `epoll` / `f2fs` GC & shrinker / `filemap` / `memory` COW / `swap_state` 7.3 热路径优化
  3. Linux 7.4 通用稳定性修复（`blk-mq` / `f2fs` / `fork` / `filemap` / `madvise` / `net`）
  4. Linux 7.4 `TCP ROCCET` 5G 拥塞控制算法
  5. `sched/core` `uclamp_validate()` 整型溢出安全修复
- **4 个精选无风险性能补丁**：
  1. `f2fs` 拥塞等待超时由 20ms 降至 6ms
  2. `f2fs` `DEF_MIN_FSYNC_BLOCKS` 由 8 提升至 20
  3. `arm64` `clear_page` 16 字节对齐加速
  4. `rcu` 宽限期工作队列改为 `WQ_UNBOUND` 减少大核唤醒
- **Clang Full LTO**：默认 `--lto=full` 全内核全局链接优化（支持在触发时切换 `full` / `thin` / `none`）
- **可选 BORE 5.1.0 调度器**：工作流 `enable_bore` 默认关闭；开启后编译适配 Android 6.1 GKI 的 BORE 补丁，并在内核版本后缀标记 `BORE5.1.0`
- **GKI KMI / ABI 自动门禁**：编译后自动比对 `Module.symvers` 与原厂 `abi_gki_aarch64.stg`，确保 **0 个导出符号 CRC 漂移**才会打包

## 触发编译

打开 **Actions** → **Build ZRAM Edition (DesireKiss)** → **Run workflow**，默认参数构建稳态版；需要 BORE 时将 `enable_bore` 设为 `true`。

## 刷入与验证

> 刷入前建议先备份原厂 `boot_a`。在 ReKernelFlasher / TWRP 中直接刷入解压后内层的 `...-AnyKernel3.zip`（脚本已锁定 `BLOCK=boot;`，仅替换 `boot` 内核镜像，不动 `init_boot` 的 KernelSU / 隐藏环境）。

开机后验证命令：
```bash
uname -a
cat /proc/sys/net/ipv4/tcp_congestion_control
cat /proc/sys/net/ipv4/tcp_available_congestion_control
cat /proc/sys/net/core/default_qdisc
# 仅 enable_bore=true 的构建提供此 sysctl
cat /proc/sys/kernel/sched_bore
wc -l < /proc/modules
```
