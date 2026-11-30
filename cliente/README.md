# VM Cliente e Testes (`cliente`)

- **VM:** `cliente` (Ubuntu 26.04 com Xfce, 2 GB RAM / 15 GB disco)
- **Responsáveis:** Augusto e Pedro
- **Rede:** Adapter 1 em Rede Interna (`cardeal-lan`), IP obtido por DHCP (`192.168.10.100` a `.200`)

## Programas usados na VM

- Firefox (para `http://www.cardeal.local` e sites externos)
- Thunderbird (envio por SMTP e leitura por IMAP, com as contas `augusto` e `pedro`)
- Wireshark (o usuário precisa estar no grupo `wireshark` para capturar)
- `dig`, `smbclient` e `curl`

## Arquivos

| Arquivo | O que faz |
| :--- | :--- |
| `setup.sh` | instala os programas acima e coloca o usuário no grupo `wireshark` |
| [`CHECKLIST_TESTES.md`](CHECKLIST_TESTES.md) | roteiro dos testes feitos no cliente |

## Como aplicar

```bash
cd cliente
sudo ./setup.sh
```

## Domínio `.local` (mDNS)

A proposta previa problema para resolver nomes `.local` no cliente por causa do mDNS (`avahi-daemon`). Nos testes não aconteceu: mesmo com `mdns4_minimal` no `/etc/nsswitch.conf`, o `www.cardeal.local` é resolvido pelo DNS da `gw`. Por isso o `setup.sh` não mexe no `nsswitch.conf`.
