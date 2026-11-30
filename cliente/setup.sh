#!/bin/bash
# Instala na VM cliente os programas usados nos testes e nas capturas.
# Rodar com o cliente ja na rede interna (a internet vem pelo gw).
# Uso: sudo ./setup.sh  (de dentro da pasta cliente/)

set -e

if [ "$EUID" -ne 0 ]; then
    echo "Execute com sudo"
    exit 1
fi

# usuario que vai usar o Wireshark (quem chamou o sudo)
USUARIO="${SUDO_USER:-aluno}"

apt-get update

# responde "sim" para a pergunta do instalador do Wireshark:
# usuario comum pode capturar pacotes (grupo wireshark)
echo "wireshark-common wireshark-common/install-setuid boolean true" | debconf-set-selections
DEBIAN_FRONTEND=noninteractive apt-get install -y wireshark dnsutils smbclient curl

usermod -aG wireshark "$USUARIO"

# no Ubuntu o navegador e o cliente de e-mail sao pacotes snap
snap install firefox
snap install thunderbird

# confere o que veio pelo DHCP e se o .local resolve pelo DNS
echo
ip -br addr
ip route | grep default
resolvectl status | grep -E "DNS Servers|DNS Domain"
grep ^hosts /etc/nsswitch.conf
getent hosts www.cardeal.local

echo
echo "Sair e entrar de novo na sessao para o grupo wireshark valer."
