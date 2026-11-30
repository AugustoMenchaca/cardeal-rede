# Servidor DNS (`gw`)

- **VM:** `gw` (`192.168.10.1/24`)
- **Responsável:** Pedro (`@pedroizk`)
- **Serviço:** `BIND9` (UDP/TCP porta 53)

## Requisitos de resolução

- **Domínio autoritativo:** `cardeal.local`
  - Registros `A`: `gw` (`192.168.10.1`), `srv` (`192.168.10.10`), `mail` (`192.168.10.20`)
  - Apontamentos para `srv` (`192.168.10.10`): `www.cardeal.local` e `arquivos.cardeal.local` (`A` ou `CNAME`)
  - Registro `MX`: apontando `cardeal.local` para `mail.cardeal.local`
- **Zona reversa:** `10.168.192.in-addr.arpa` (registros `PTR` para `gw`, `srv` e `mail`)
- **Nomes externos:** encaminhamento (`forwarders`) para o DNS do NAT do VirtualBox (ex.: `10.0.2.3`)

## Arquivos

| Arquivo | Destino na VM |
| :--- | :--- |
| `named.conf.options` | `/etc/bind/named.conf.options` (escuta na LAN, recursão só para a LAN, forwarder `10.0.2.3`) |
| `named.conf.local` | `/etc/bind/named.conf.local` (declara as duas zonas) |
| `db.cardeal.local` | `/etc/bind/db.cardeal.local` (zona direta: `A`, `CNAME`, `MX`) |
| `db.192.168.10` | `/etc/bind/db.192.168.10` (zona reversa: `PTR`) |
| `setup.sh` | instala o BIND, valida com `named-checkconf`/`named-checkzone` e reinicia o serviço |

> Ao alterar uma zona, aumentar o número de serial no `SOA` (formato `AAAAMMDDnn`).

## Como aplicar

```bash
cd dns
sudo ./setup.sh
```

No final o script já faz algumas consultas em `127.0.0.1` para conferir.

## Como testar

No `cliente` (que recebe `192.168.10.1` como DNS pelo DHCP):

```bash
dig www.cardeal.local
dig arquivos.cardeal.local
dig mail.cardeal.local
dig cardeal.local MX
dig -x 192.168.10.20
dig example.com
```

No Ubuntu a seção `SERVER` do `dig` mostra `127.0.0.53`, que é o systemd-resolved do próprio cliente repassando a consulta para o `192.168.10.1`. Para ver o servidor direto, usar `dig @192.168.10.1 www.cardeal.local`. Na captura do Wireshark o pacote aparece indo para `192.168.10.1` dos dois jeitos.

> No Ubuntu Desktop, o `.local` pode ser resolvido via mDNS antes do DNS. Se o `dig` funcionar mas o navegador ou o `ping` não, o problema é esse (ver [`cliente/`](../cliente/README.md)).
