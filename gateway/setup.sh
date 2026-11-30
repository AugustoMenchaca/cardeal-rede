#!/bin/bash
# Configura a VM gw: interfaces de rede, ip_forward e NAT com nftables.
# Uso: sudo ./setup.sh  (de dentro da pasta gateway/)

set -e

# nomes das placas, conferir com "ip a" antes de rodar
# VirtualBox no Windows: enp0s3 (NAT) e enp0s8 (rede interna)
# VirtualBox no Mac ARM: enp0s8 (NAT) e enp0s9 (rede interna)
# da para trocar aqui ou passar na chamada: sudo WAN=enp0s8 LAN=enp0s9 ./setup.sh
WAN="${WAN:-enp0s3}"
LAN="${LAN:-enp0s8}"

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

# os arquivos do repo usam enp0s3/enp0s8, o sed troca pelos nomes de cima
sed -e "s/enp0s8/$LAN/g" -e "s/enp0s3/$WAN/g" 01-gw.yaml > /etc/netplan/01-gw.yaml
chmod 600 /etc/netplan/01-gw.yaml
netplan apply

# roteamento
cp 99-ip-forward.conf /etc/sysctl.d/99-ip-forward.conf
sysctl --system > /dev/null

# NAT
sed -e "s/enp0s8/$LAN/g" -e "s/enp0s3/$WAN/g" nftables.conf > /etc/nftables.conf
nft -c -f /etc/nftables.conf
systemctl enable nftables
systemctl restart nftables

echo
ip -br addr
echo "ip_forward = $(cat /proc/sys/net/ipv4/ip_forward)"
nft list ruleset
