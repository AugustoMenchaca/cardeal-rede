#!/bin/bash
# Prepara o IP fixo da VM mail (192.168.10.20) para a fase B.
# NAO aplica na hora: o IP novo derrubaria o SSH pela placa NAT.
# Uso: sudo bash rede.sh  (de dentro da pasta email/)
# Depois: sudo poweroff, trocar o Adaptador 1 para Rede Interna cardeal-lan e ligar.

set -e

if [ "$EUID" -ne 0 ]; then
    echo "Execute com sudo"
    exit 1
fi

cd "$(dirname "$0")"

sed -i 's/\r$//' 01-mail.yaml

# tira o arquivo padrao do instalador e usa o nosso
if [ -f /etc/netplan/50-cloud-init.yaml ]; then
    mv /etc/netplan/50-cloud-init.yaml /root/50-cloud-init.yaml.orig
fi

# impede o cloud-init de recriar a configuracao de rede no boot
if [ -d /etc/cloud/cloud.cfg.d ]; then
    echo "network: {config: disabled}" > /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg
fi

install -m 600 01-mail.yaml /etc/netplan/01-mail.yaml
# testa a sintaxe sem aplicar
netplan generate

echo
echo "Pronto. Agora: sudo poweroff e trocar a rede da VM no VirtualBox."
