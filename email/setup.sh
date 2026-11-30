#!/usr/bin/env bash
# Configura Postfix + Dovecot 2.4 na VM mail. Rodar: cd email && sudo ./setup.sh
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
[ "$(id -u)" -eq 0 ] || { echo "Rode com sudo"; exit 1; }

echo "== Postfix =="
echo "cardeal.local" > /etc/mailname
postconf -e 'myhostname = mail.cardeal.local'
postconf -e 'mydomain = cardeal.local'
postconf -e 'myorigin = $mydomain'
postconf -e 'mydestination = $myhostname, $mydomain, localhost'
postconf -e 'mynetworks = 127.0.0.0/8, 192.168.10.0/24'
postconf -e 'inet_interfaces = all'
postconf -e 'inet_protocols = ipv4'
postconf -e 'home_mailbox = Maildir/'
postconf -e 'mailbox_size_limit = 0'
postconf -e 'smtpd_tls_security_level = none'
postconf -e 'smtp_tls_security_level = none'
postfix check

echo "== Dovecot =="
install -m 644 "$DIR/dovecot-cardeal.conf" /etc/dovecot/conf.d/99-cardeal.conf
doveconf -n > /dev/null   # falha aqui se a sintaxe estiver errada

echo "== Servicos =="
systemctl enable postfix dovecot
systemctl restart postfix dovecot
systemctl --no-pager --lines=0 status postfix dovecot | grep -E 'Active|●' || true

echo
echo "Pronto. Portas abertas:"
ss -tln | grep -E ':(25|143)\b' || echo "ATENCAO: 25/143 nao estao escutando"
