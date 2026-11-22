# Servidor DHCP (`gw`)

- **VM:** `gw` (`192.168.10.1/24`)
- **Responsável:** Pedro (`@pedroizk`)
- **Serviço:** `isc-dhcp-server` (UDP portas 67/68)

## Parâmetros previstos

- **Sub-rede:** `192.168.10.0` / máscara `255.255.255.0`
- **Faixa dinâmica:** `192.168.10.100` a `192.168.10.200` (excluindo `.1` e a faixa `.2–.49` reservada a servidores)
- **Gateway padrão (`option routers`):** `192.168.10.1`
- **Servidor DNS (`option domain-name-servers`):** `192.168.10.1`
- **Domínio (`option domain-name`):** `cardeal.local`

## O que colocar nesta pasta

- `dhcpd.conf` (`/etc/dhcp/dhcpd.conf`)
- `isc-dhcp-server` (`/etc/default/isc-dhcp-server` especificando `INTERFACESv4` apontando apenas para a placa LAN)
- Script de instalação/aplicação (`setup.sh`)
