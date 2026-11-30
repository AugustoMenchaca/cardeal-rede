# Gateway / NAT (`gw`)

- **VM:** `gw` (Ubuntu Server sem GUI — 768 MB RAM / 8 GB disco)
- **Responsável:** Pedro (`@pedroizk`)
- **Interfaces:**
  - WAN: NAT do VirtualBox (`10.0.2.0/24`)
  - LAN: Rede Interna `cardeal-lan` — IP estático `192.168.10.1/24`

## Arquivos

| Arquivo | Destino na VM |
| :--- | :--- |
| `01-gw.yaml` | `/etc/netplan/01-gw.yaml` |
| `99-ip-forward.conf` | `/etc/sysctl.d/99-ip-forward.conf` |
| `nftables.conf` | `/etc/nftables.conf` |
| `setup.sh` | copia os arquivos acima e aplica tudo |

Os arquivos usam os nomes de placa do VirtualBox no Windows (`enp0s3` = NAT, `enp0s8` = rede interna). No VirtualBox do Mac (ARM) os nomes mudam para `enp0s8` (NAT) e `enp0s9` (rede interna). Conferir com `ip a` antes de rodar. Se for diferente não precisa editar os arquivos, o `setup.sh` troca os nomes pelas variáveis `WAN` e `LAN`.

## Como aplicar

```bash
cd gateway
sudo ./setup.sh                          # Windows (enp0s3 / enp0s8)
sudo WAN=enp0s8 LAN=enp0s9 ./setup.sh    # Mac ARM
```

Para conferir:

```bash
ip -br addr                    # placa da LAN com 192.168.10.1/24
sysctl net.ipv4.ip_forward     # = 1
sudo nft list ruleset          # tabelas filter e nat carregadas
ping -c 3 8.8.8.8              # a gw tem internet pela WAN
```

Depois reiniciar a VM (`sudo reboot`) e repetir os comandos para ver se tudo continuou ativo.

## Pontos de atenção

- Garantir persistência das regras de `nftables` e do `ip_forward` após reboot da VM `gw`.
- Não ativar servidor DHCP do VirtualBox na rede interna `cardeal-lan`.
- Com 512 MB a VM não liga no Ubuntu 26.04 (kernel panic por falta de memória no boot). Com 768 MB sobe normal e sobra memória com os três serviços rodando.
