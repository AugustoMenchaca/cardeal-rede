#!/bin/bash
# Prepara o IP fixo da VM srv (192.168.10.10) para a fase B.
# NAO aplica na hora: o IP novo derrubaria o SSH pela placa NAT.
# Uso: sudo bash rede.sh  (de dentro da pasta web/)
# Depois: sudo poweroff, trocar o Adaptador 1 para Rede Interna cardeal-lan e ligar.

set -e

if [ "$EUID" -ne 0 ]; then
    echo "Execute com sudo"
    exit 1
fi

cd "$(dirname "$0")"

sed -i 's/\r$//' 01-srv.yaml

# tira os arquivos padrao do instalador e usa o nosso. O 00-installer-config
# prende a placa ao MAC da VM de origem, entao quebra em VM clonada
for arquivo in 00-installer-config.yaml 50-cloud-init.yaml; do
    if [ -f /etc/netplan/$arquivo ]; then
        mv /etc/netplan/$arquivo /root/$arquivo.orig
    fi
done

# impede o cloud-init de recriar a configuracao de rede no boot
if [ -d /etc/cloud/cloud.cfg.d ]; then
    echo "network: {config: disabled}" > /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg
fi

install -m 600 01-srv.yaml /etc/netplan/01-srv.yaml
# testa a sintaxe sem aplicar
netplan generate

echo
ls -l /etc/netplan
