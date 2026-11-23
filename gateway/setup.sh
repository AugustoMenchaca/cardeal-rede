#!/bin/bash
# Configura a VM gw: interfaces de rede, ip_forward e NAT com nftables.
# Uso: sudo ./setup.sh  (de dentro da pasta gateway/)

set -e

if [ "$EUID" -ne 0 ]; then
    echo "Execute com sudo"
    exit 1
fi

cd "$(dirname "$0")"

apt-get update
apt-get install -y nftables

# rede: tira o arquivo padrao do instalador e usa o nosso
if [ -f /etc/netplan/50-cloud-init.yaml ]; then
    mv /etc/netplan/50-cloud-init.yaml /root/50-cloud-init.yaml.orig
fi

# impede o cloud-init de recriar a configuracao de rede no boot
if [ -d /etc/cloud/cloud.cfg.d ]; then
    echo "network: {config: disabled}" > /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg
fi

install -m 600 01-gw.yaml /etc/netplan/01-gw.yaml
netplan apply

# roteamento
cp 99-ip-forward.conf /etc/sysctl.d/99-ip-forward.conf
sysctl --system > /dev/null

# NAT
cp nftables.conf /etc/nftables.conf
nft -c -f /etc/nftables.conf
systemctl enable nftables
systemctl restart nftables

echo
ip -br addr
echo "ip_forward = $(cat /proc/sys/net/ipv4/ip_forward)"
nft list ruleset
