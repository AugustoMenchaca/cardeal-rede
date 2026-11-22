# VM Cliente e Testes (`cliente`)

- **VM:** `cliente` (Debian 12 com GUI — 2 GB RAM / 15 GB disco)
- **Responsáveis:** Augusto e Pedro
- **Rede:** Adapter 1 em Rede Interna (`cardeal-lan`), IP obtido dinamicamente via DHCP (`192.168.10.100–200`)

## Ferramentas necessárias na VM

- Navegador web (para `http://www.cardeal.local` e sites externos)
- Mozilla Thunderbird (para envio via SMTP e leitura via IMAP)
- Wireshark (com permissão de captura na interface LAN)
- Utilitários CLI: `dig` (`dnsutils`), `smbclient`, `isc-dhcp-client` (`dhclient`), `curl`, `iproute2`

## Atenção ao domínio `.local` (mDNS)

Distribuições Linux com `avahi-daemon` tentam resolver nomes `.local` via mDNS antes do DNS unicast. Caso ocorra falha de resolução no cliente:
- Ajustar `/etc/nsswitch.conf` (priorizando `dns` antes de `mdns4_minimal` ou removendo `mdns4_minimal`) ou desativar `avahi-daemon`.
- Documentar a configuração/script adotado nesta pasta e registrar no relatório final.

## O que colocar nesta pasta

- Eventual script de ajuste do cliente (`setup.sh` / backup do `nsswitch.conf`).
- Acompanhamento de validação em [`CHECKLIST_TESTES.md`](CHECKLIST_TESTES.md).
