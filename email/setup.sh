#!/bin/bash
# Instala e configura o servidor de e-mail (Postfix + Dovecot 2.4) na VM mail.
# Uso: sudo bash setup.sh  (de dentro da pasta email/)

set -e

if [ "$EUID" -ne 0 ]; then
    echo "Execute com sudo"
    exit 1
fi

cd "$(dirname "$0")"

# arquivo copiado do Windows pode vir com CRLF
sed -i 's/\r$//' dovecot-cardeal.conf

# bsd-mailx e netcat so servem para os testes no final
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y postfix dovecot-imapd bsd-mailx netcat-openbsd

# cada usuario do Linux vira um endereco usuario@cardeal.local
for par in augusto:Augusto123 pedro:Pedro123; do
    usuario="${par%%:*}"
    id "$usuario" > /dev/null 2>&1 || useradd -m -s /bin/bash "$usuario"
    echo "$par" | chpasswd
done

# o instalador grava o dominio errado (mailcardeal.local), entao regravamos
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

cp dovecot-cardeal.conf /etc/dovecot/conf.d/99-cardeal.conf
# testa a sintaxe antes de reiniciar os servicos
doveconf -n > /dev/null

systemctl enable postfix dovecot
systemctl restart postfix dovecot
sleep 2

# teste SMTP: o e-mail tem que aparecer na caixa do pedro
echo "teste do setup.sh" | mail -s "teste $(date +%T)" pedro@cardeal.local
sleep 2
echo
echo "ultimo e-mail em /home/pedro/Maildir/new:"
ls /home/pedro/Maildir/new | tail -1

# teste IMAP: logo apos o restart a autenticacao do Dovecot demora a ficar
# pronta, por isso a conexao fica aberta 4 s e ha ate 5 tentativas
resposta=""
for tentativa in 1 2 3 4 5; do
    resposta="$( { printf 'a login pedro Pedro123\na select inbox\na logout\n'; sleep 4; } \
                 | nc -w 10 127.0.0.1 143 || true )"
    echo "$resposta" | grep -q 'READ-WRITE' && break
    sleep 2
done

echo
if echo "$resposta" | grep -q 'READ-WRITE'; then
    echo "$resposta" | grep -E 'Logged in|EXISTS|READ-WRITE' | cut -c1-80
else
    echo "IMAP falhou. Resposta do servidor:"
    echo "$resposta"
    exit 1
fi

postconf -n > main.cf

echo
ss -tln | grep -E ':(25|143)\b'
systemctl status postfix dovecot --no-pager --lines=0 | grep -E '●|Active'
