#!/bin/bash
# Instala e configura o servidor web (Apache) na VM srv.
# Uso: sudo bash setup.sh  (de dentro da pasta web/)

set -e

if [ "$EUID" -ne 0 ]; then
    echo "Execute com sudo"
    exit 1
fi

cd "$(dirname "$0")"

# arquivos copiados do Windows podem vir com CRLF
sed -i 's/\r$//' www.cardeal.local.conf index.html

apt-get update
apt-get install -y apache2 curl

mkdir -p /var/www/cardeal
cp index.html /var/www/cardeal/index.html

cp www.cardeal.local.conf /etc/apache2/sites-available/www.cardeal.local.conf
a2dissite 000-default > /dev/null
a2ensite www.cardeal.local > /dev/null

# testa a sintaxe antes de reiniciar o servico
apache2ctl configtest

systemctl enable apache2
systemctl restart apache2

# o DNS ainda pode nao existir, entao o nome vai no cabecalho Host
echo
curl -s -o /dev/null -w "HTTP %{http_code} em www.cardeal.local\n" -H "Host: www.cardeal.local" http://127.0.0.1/
ss -tln | grep ':80\b'
