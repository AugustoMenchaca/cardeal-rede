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

## O que colocar nesta pasta

- `named.conf.options`
- `named.conf.local`
- Arquivo da zona direta (ex.: `db.cardeal.local`)
- Arquivo da zona reversa (ex.: `db.192.168.10`)
- Script de instalação, validação (`named-checkconf` / `named-checkzone`) e aplicação (`setup.sh`)
