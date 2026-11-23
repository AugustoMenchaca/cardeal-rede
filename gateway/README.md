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

## Arquivos

| Arquivo | Destino na VM |
| :--- | :--- |
| `01-gw.yaml` | `/etc/netplan/01-gw.yaml` |
| `99-ip-forward.conf` | `/etc/sysctl.d/99-ip-forward.conf` |
| `nftables.conf` | `/etc/nftables.conf` |
| `setup.sh` | copia os arquivos acima e aplica tudo |

Os nomes das interfaces (`enp0s3` = NAT, `enp0s8` = rede interna) são os padrões do VirtualBox. Conferir com `ip a` antes de rodar e ajustar no `01-gw.yaml` e no `nftables.conf` se for diferente.

## Como aplicar

```bash
cd gateway
sudo ./setup.sh
```

Para conferir:

```bash
ip -br addr                    # enp0s8 com 192.168.10.1/24
sysctl net.ipv4.ip_forward     # = 1
sudo nft list ruleset          # tabelas filter e nat carregadas
ping -c 3 8.8.8.8              # a gw tem internet pela WAN
```

Depois reiniciar a VM (`sudo reboot`) e repetir os comandos para ver se tudo continuou ativo.

## Pontos de atenção

- Garantir persistência das regras de `nftables` e do `ip_forward` após reboot da VM `gw`.
- Não ativar servidor DHCP do VirtualBox na rede interna `cardeal-lan`.
