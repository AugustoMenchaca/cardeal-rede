# Topologia da Rede

Diagrama da infraestrutura, usado também no relatório.

## Arquivos

- `topologia.png`: imagem do diagrama.
- `topologia.drawio`: arquivo fonte, feito no draw.io.

## O que aparece no diagrama

- Internet e interface WAN (NAT do VirtualBox, `10.0.2.15`) da VM `gw`.
- VM `gw` (`192.168.10.1`) com Gateway/NAT, DHCP e DNS.
- Rede interna `cardeal-lan` (`192.168.10.0/24`).
- VM `srv` (`192.168.10.10`) com Apache e Samba.
- VM `mail` (`192.168.10.20`) com Postfix e Dovecot.
- VM `cliente` (DHCP, `192.168.10.100` a `.200`) para testes e Wireshark.
