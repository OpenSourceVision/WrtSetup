# ImmortalWrt 旁路由配置

用 uci-defaults 脚本在固件首次启动时自动完成旁路由配置（改 IP、关 DHCP、开 NAT 伪装等），插上就能用。

## 文件说明

| 文件 | 用途 |
|:--|:--|
| `Bypass-25.12.sh` | 首次启动配置脚本，填入固件选择器 |
| `Software.md` | 预装软件包清单及用途 |
| `Expansion.md` | 固件镜像扩容指南 |

## 快速开始

1. 打开固件选择器：<https://firmware-selector.immortalwrt.org/>
2. 输入设备型号，选择 25.12 版本。
3. 复制下面整行清单（106 个包，含默认基础包），整段粘贴到「预安装的软件包」框中（覆盖默认内容）。各包用途与透明代理依赖说明见 [Software.md](./Software.md)。

```text
apk-openssl autocore automount base-files block-mount ca-bundle default-settings-chn dnsmasq-full dropbear fdisk firewall4 fstools grub2-bios-setup i915-firmware-dmc kmod-8139cp kmod-8139too kmod-button-hotplug kmod-e1000e kmod-fs-f2fs kmod-i40e kmod-igb kmod-igbvf kmod-igc kmod-ixgbe kmod-ixgbevf kmod-nf-nathelper kmod-nft-offload kmod-pcnet32 kmod-r8101 kmod-r8125 kmod-r8126 kmod-r8168 kmod-tulip kmod-usb-hid kmod-usb-net kmod-usb-net-asix kmod-usb-net-asix-ax88179 kmod-usb-net-rtl8150 kmod-usb-net-rtl8152-vendor kmod-vmxnet3 libc libgcc libustream-openssl logd luci mkf2fs mtd netifd nftables odhcp6c odhcpd-ipv6only partx-utils ppp ppp-mod-pppoe procd-ujail uci uclient-fetch urandom-seed urngd kmod-amazon-ena kmod-amd-xgbe kmod-bnx2 kmod-e1000 kmod-dwmac-intel kmod-forcedeth kmod-fs-vfat kmod-tg3 kmod-drm-i915 luci-i18n-base-zh-cn luci-i18n-firewall-zh-cn luci-i18n-package-manager-zh-cn openssh-sftp-server curl wget-ssl nano htop iperf3 luci-theme-argon luci-app-diskman luci-i18n-diskman-zh-cn luci-app-ttyd luci-i18n-ttyd-zh-cn kmod-nft-queue kmod-nfnetlink-queue kmod-tun kmod-nft-tproxy kmod-nft-socket kmod-nft-nat ip-full ipset kmod-inet-diag bash coreutils-nohup kmod-fs-ext4 e2fsprogs kmod-fs-ntfs3 kmod-fs-exfat kmod-usb-storage smartmontools tcpdump bind-dig ethtool unzip tar irqbalance kmod-tcp-bbr
```

<img src="./预安装的软件包.png" alt="预安装的软件包" />

4. 把 [`Bypass-25.12.sh`](./Bypass-25.12.sh) 的内容复制到「首次启动时运行的脚本（uci-defaults）」。

<img src="./首次启动时运行的脚本（uci-defaults）.png" alt="首次启动时运行的脚本" />

5. 点击「请求构建」，下载 **COMBINED-EFI (SQUASHFS)** 镜像。

## 默认网络参数

| 项 | 值 |
|:--|:--|
| 旁路由 IP | `192.168.110.110` |
| 网关 / DNS | `192.168.110.1`（主路由） |
| DHCP | 关闭（由主路由分配） |

脚本还会开启 LAN 口 NAT 伪装（masq），否则流量会被主路由直接回传给客户端、绕过旁路由，导致上网很慢；同时关闭软/硬件流量卸载（避免透明代理被绕过）、关闭旁路由自身的 IPv6 前缀分配与 RA/DHCPv6 下发（避免与主路由冲突），并配置 NTP 时间同步。

## 客户端设置

客户端的网关和 DNS 都要指向 `192.168.110.110`（可手动设置，或在主路由 DHCP 中下发）。**DNS 必须指向旁路由，否则分流不生效。**

若主路由开启了 IPv6 并下发 RA，客户端仍可能通过 IPv6 直连主路由绕过旁路由，需要在主路由侧关闭 IPv6 下发或单独配置 IPv6 分流；脚本只保证旁路由自身不抢发 IPv6 广播。

## 访问管理

- Web：`http://192.168.110.110`
- SSH：`ssh root@192.168.110.110`
- 默认无密码，首次登录需设置

## 自定义

改 IP 等参数可编辑 `Bypass-25.12.sh` 开头的 `LAN_IP`、`MAIN_GATEWAY` 后重新构建；或启动后用 UCI 命令临时修改：

```bash
uci set network.lan.ipaddr='192.168.110.111'
uci set network.lan.gateway='192.168.110.1'
uci commit network
```
