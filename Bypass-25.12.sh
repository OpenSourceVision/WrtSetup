#!/bin/sh
exec >/tmp/setup.log 2>&1

# 旁路由自身 IP
LAN_IP="192.168.110.110/24"
# 主路由网关（请改成你实际的主路由 IP）
MAIN_GATEWAY="192.168.110.1"

# 设置 LAN IP，默认路由与上游 DNS 指向主路由
uci set network.lan.ipaddr="$LAN_IP"
uci set network.lan.gateway="$MAIN_GATEWAY"
uci set network.lan.dns="$MAIN_GATEWAY"
# 不分配 IPv6 前缀，避免旁路由给客户端发 IPv6 地址
uci -q delete network.lan.ip6assign
uci commit network

# 关闭旁路由 DHCP（由主路由统一分配）
uci set dhcp.lan.ignore='1'
# 关闭 odhcpd 的 RA / DHCPv6 / NDP，避免与主路由的 IPv6 广播冲突
uci set dhcp.lan.ra='disabled'
uci set dhcp.lan.dhcpv6='disabled'
uci set dhcp.lan.ndp='disabled'
uci commit dhcp

# 防火墙 LAN 区开启动态伪装（masq），让回程流量经旁路由返回，避免三角路由
LAN_ZONE=$(uci -q show firewall | grep "\.name='lan'" | cut -d. -f2 | head -n1)
[ -z "$LAN_ZONE" ] && LAN_ZONE='@zone[0]'
uci set "firewall.$LAN_ZONE.masq=1"
# 关闭软/硬件流量卸载，避免绕过 netfilter 导致透明代理与 DNS 分流失效
uci set firewall.@defaults[0].flow_offloading='0'
uci set firewall.@defaults[0].flow_offloading_hw='0'
uci commit firewall

# NTP 时间同步
uci set system.ntp.enabled='1'
uci set system.ntp.enable_server='0'
uci -q delete system.ntp.server
uci add_list system.ntp.server='ntp.aliyun.com'
uci add_list system.ntp.server='time1.cloud.tencent.com'
uci add_list system.ntp.server='cn.pool.ntp.org'
uci commit system

exit 0
