# Topologia da Rede

Armazene aqui o diagrama final da infraestrutura para entrega e inclusão no relatório.

## Arquivos esperados

- `topologia.png` — imagem final do diagrama (obrigatório conforme enunciado).
- Arquivo fonte editável (ex.: `.drawio`, `.svg` ou `.mmd`), se utilizado.

## Elementos que devem constar no diagrama

- Internet e interface WAN (NAT do VirtualBox, ex.: `10.0.2.15`) da VM `gw`.
- VM `gw` (`192.168.10.1`) com serviços Gateway/NAT, DHCP e DNS.
- Segmento de rede interna `cardeal-lan` (`192.168.10.0/24`).
- VM `srv` (`192.168.10.10`) com Apache e Samba.
- VM `mail` (`192.168.10.20`) com Postfix e Dovecot.
- VM `cliente` (DHCP `192.168.10.100–200`) para testes e Wireshark.
