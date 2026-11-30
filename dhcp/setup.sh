#!/bin/bash
# Instala e configura o servidor DHCP (isc-dhcp-server) na VM gw.
# Rodar depois do gateway/setup.sh, com a enp0s8 ja em 192.168.10.1.
# Uso: sudo ./setup.sh  (de dentro da pasta dhcp/)

set -e

# placa da rede interna, a mesma usada no gateway/setup.sh
# (enp0s8 no VirtualBox do Windows, enp0s9 no Mac ARM)
LAN="${LAN:-enp0s8}"

if [ "$EUID" -ne 0 ]; then
    echo "Execute com sudo"
    exit 1
fi

cd "$(dirname "$0")"

apt-get update
apt-get install -y isc-dhcp-server

cp dhcpd.conf /etc/dhcp/dhcpd.conf
sed "s/enp0s8/$LAN/" isc-dhcp-server > /etc/default/isc-dhcp-server

# testa a sintaxe antes de reiniciar o servico
dhcpd -t -cf /etc/dhcp/dhcpd.conf

# nao usamos DHCPv6
systemctl disable --now isc-dhcp-server6 2>/dev/null || true

systemctl enable isc-dhcp-server
systemctl restart isc-dhcp-server

echo
systemctl status isc-dhcp-server --no-pager
