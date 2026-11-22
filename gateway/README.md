# Gateway / NAT (`gw`)

- **VM:** `gw` (Ubuntu Server sem GUI — 512 MB RAM / 8 GB disco)
- **Responsável:** Pedro (`@pedroizk`)
- **Interfaces:**
  - WAN: NAT do VirtualBox (`10.0.2.0/24`)
  - LAN: Rede Interna `cardeal-lan` — IP estático `192.168.10.1/24`

## O que colocar nesta pasta

- Configuração de interfaces de rede via Netplan (`/etc/netplan/*.yaml`).
- Configuração de encaminhamento IPv4 persistente (`net.ipv4.ip_forward = 1` em `/etc/sysctl.d/`).
- Regras de NAT/masquerade com `nftables` (`/etc/nftables.conf`) persistentes ao reiniciar (`systemctl enable nftables`).
- Script de provisionamento/aplicação (`setup.sh`).

## Pontos de atenção

- Garantir persistência das regras de `nftables` e do `ip_forward` após reboot da VM `gw`.
- Não ativar servidor DHCP do VirtualBox na rede interna `cardeal-lan`.
