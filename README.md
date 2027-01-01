> 当前分支：**`memcomp`（满血 Memcomp + LZ4KDS 实验版）** ｜ [返回仓库总览 (`main`)](https://github.com/DesireKiss/houji-gki) ｜ [切换到纯净 ZRAM 稳态版 (`zram`)](https://github.com/DesireKiss/houji-gki/tree/zram)

# 小米 14 (houji) GKI 6.1 定制内核（Memcomp 满血版）

专为 **小米 14（`houji` / SM8650 / 澎湃 OS `OS4.0.2.0` / `6.1.157-android14-11`）** 打造的满血 **Memcomp + LZ4KDS (SDDC v2) + BBRv3 + ROCCET + Zstd v1.6.0 + Full LTO** 云编译仓库。

## 核心亮点：完全不动 vendor_boot_a，纯 AK3 一键只刷 boot_a！

通过内置 [0032-memcomp-skip-external-zram-zsmalloc-modules.patch](patches/memcomp/0032-memcomp-skip-external-zram-zsmalloc-modules.patch)，在 `CONFIG_MEMCOMP=y` 时内核自动对外部 `zram.ko` / `zsmalloc.ko` 加载请求返回 `-EEXIST`（AOSP `libmodprobe` 将其视为已就绪成功），从而：
- **`vendor_boot_a` 100% 原封不动**，无需手动重打包 `vendor_boot` 或 `boot` cmdline；
- 依赖 `zsmalloc` 的小米原厂模块（如 `node_cache.ko`）无缝绑定到内核内置的 `zsmalloc`；
- 刷入与回滚均只需在 ReKernelFlasher 里刷对应的 AnyKernel3 压缩包（3 秒切回普通 ZRAM 版）。

## 完整特性清单

- **Memcomp 同步内存压缩后端**（基于 `nakixii/memcomp` 与 `devil966` 6.1.157 移植）：绕开 ZRAM 块设备层，默认启用 **`lz4kds`（SDDC v2 重复页去重 + 增量压缩）**，也支持工作流下拉切换 `lz4kd` / `zstd` / `lz4`
- **Linux 7.3 / 7.4 安全性能回移补丁**（`0023`–`0031`）：MGLRU 可执行代码页优先保护与修复、`zsmalloc` 锁外释放物理页、F2FS checkpoint NAT 预读与缓存覆盖写快路径、`uclamp_validate` 修复、17 项 v7.4 稳定性修复
- **19 种 TCP 拥塞控制算法**：**BBRv3**（默认，含 TCP PLB）+ Linux 7.4 **ROCCET** + 17 种经典算法（`bbr`、`cubic`、`reno`、`westwood`、`bic`、`htcp`、`hstcp`、`hybla`、`vegas`、`nv`、`scalable`、`lp`、`veno`、`yeah`、`illinois`、`dctcp`、`cdg`）
- **开机原生 `fq` + `cake` + 网络协议栈全家桶**：`IP Set`、`IPv6 NAT / MASQUERADE`、`Netfilter TTL / HL`、`CONNMARK`
- **Zstd v1.6.0 内核压缩库回移植** + **4 个精选无风险性能补丁**（F2FS×2 + ARM64 `clear_page` 16B 对齐 + RCU `WQ_UNBOUND`）
- **Clang Full LTO（`--lto=full`）** + **专属名称 `6.1.157-android14-11-DesireKiss-memcomp`** + **真实 UTC 编译时间**
- **可选 BORE 5.1.0 调度器**：工作流 `enable_bore` 默认关闭；开启后编译适配 Android 6.1 GKI 的 BORE 补丁，并在内核版本后缀标记 `BORE5.1.0`
- **GKI KMI / ABI 自动门禁**：强制校验 0 个导出符号 CRC 漂移（含内置 `zs_*` 符号）

## 刷入前准备与开机调优

1. **关闭小米“内存扩展”**：`设置 → 更多设置 → 内存扩展 → 关闭`（按 `nakixii` 白皮书实测，无盘 swap 时 memcomp 缺页尾延迟优势最大）。
2. **刷入 AK3**：下载 Actions 产物解压一次，在 ReKernelFlasher 选当前槽位（`_a`）刷入内层 `...-AnyKernel3.zip` 并重启。
3. **开启 MGLRU（推荐）**：把产物里的 `95_memcomp_mglru.sh` 放到 `/data/adb/service.d/` 并 `chmod 755`，开机后自动将 `/sys/kernel/mm/lru_gen/enabled` 设为 `0x3`（澎湃 OS 默认将其关闭为 `0x0000`）。

## 开机验收命令
```bash
uname -a
cat /sys/kernel/mm/memcomp/compressor
cat /sys/kernel/mm/memcomp/stat
cat /sys/kernel/mm/memcomp/sddc
cat /sys/kernel/mm/lru_gen/enabled
# 仅 enable_bore=true 的构建提供此 sysctl
cat /proc/sys/kernel/sched_bore
cat /proc/sys/net/ipv4/tcp_congestion_control
cat /proc/sys/net/core/default_qdisc
ls /sys/block | grep zram || echo "NO_ZRAM_OK"
wc -l < /proc/modules
```
