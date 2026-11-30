#!/bin/bash
# Instala e configura o servidor DNS (BIND9) na VM gw.
# Rodar depois do gateway/setup.sh, com a enp0s8 ja em 192.168.10.1.
# Uso: sudo ./setup.sh  (de dentro da pasta dns/)

set -e

if [ "$EUID" -ne 0 ]; then
    echo "Execute com sudo"
    exit 1
fi

cd "$(dirname "$0")"

apt-get update
apt-get install -y bind9 bind9-utils dnsutils

cp named.conf.options /etc/bind/named.conf.options
cp named.conf.local /etc/bind/named.conf.local
cp db.cardeal.local /etc/bind/db.cardeal.local
cp db.192.168.10 /etc/bind/db.192.168.10

# valida a configuracao e as zonas antes de reiniciar
named-checkconf
named-checkzone cardeal.local /etc/bind/db.cardeal.local
named-checkzone 10.168.192.in-addr.arpa /etc/bind/db.192.168.10

# no Ubuntu o servico se chama named (bind9 e so um apelido)
systemctl enable named
systemctl restart named

echo
echo "www.cardeal.local  -> $(dig @127.0.0.1 www.cardeal.local +short | tail -n 1)"
echo "mail.cardeal.local -> $(dig @127.0.0.1 mail.cardeal.local +short)"
echo "MX cardeal.local   -> $(dig @127.0.0.1 cardeal.local MX +short)"
echo "192.168.10.10      -> $(dig @127.0.0.1 -x 192.168.10.10 +short)"
echo "example.com        -> $(dig @127.0.0.1 example.com +short | head -n 1)"
