#!/bin/bash
# Instala e configura o servidor de arquivos (Samba) na VM srv.
# Uso: sudo bash setup.sh  (de dentro da pasta samba/)

set -e

if [ "$EUID" -ne 0 ]; then
    echo "Execute com sudo"
    exit 1
fi

cd "$(dirname "$0")"

# arquivos copiados do Windows podem vir com CRLF
sed -i 's/\r$//' smb.conf

apt-get update
apt-get install -y samba smbclient

groupadd -f producao
groupadd -f projetos

# usuario:senha:grupos (senhas de teste, ver ../email/CREDENCIAIS.md)
# o usuario Samba precisa existir no Linux, mas nao faz login no shell
for linha in augusto:Augusto123:producao,projetos pedro:Pedro123:projetos; do
    IFS=: read -r usuario senha grupos <<< "$linha"
    id "$usuario" > /dev/null 2>&1 || useradd -M -s /usr/sbin/nologin "$usuario"
    usermod -aG "$grupos" "$usuario"
    printf '%s\n%s\n' "$senha" "$senha" | smbpasswd -a -s "$usuario"
done

# setgid (2) faz os arquivos novos herdarem o grupo da pasta
for pasta in producao projetos; do
    mkdir -p /srv/samba/$pasta
    chown root:$pasta /srv/samba/$pasta
    chmod 2770 /srv/samba/$pasta
done

cp smb.conf /etc/samba/smb.conf
# testa a sintaxe antes de reiniciar os servicos
testparm -s > /dev/null

systemctl enable smbd nmbd
systemctl restart smbd nmbd
sleep 2

# teste: augusto entra nos dois, pedro so em projetos
echo
echo "augusto em producao:"
smbclient //127.0.0.1/producao -U augusto%Augusto123 -c 'ls' | tail -2
echo "pedro em projetos:"
smbclient //127.0.0.1/projetos -U pedro%Pedro123 -c 'ls' | tail -2
echo "pedro em producao (deve ser negado):"
smbclient //127.0.0.1/producao -U pedro%Pedro123 -c 'ls' 2>&1 | tail -1 || true

echo
ss -tln | grep ':445\b'
systemctl status smbd nmbd --no-pager --lines=0 | grep -E '●|Active'
