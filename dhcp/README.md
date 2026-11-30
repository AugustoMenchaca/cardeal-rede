# Servidor DHCP (`gw`)

- **VM:** `gw` (`192.168.10.1/24`)
- **Responsável:** Pedro (`@pedroizk`)
- **Serviço:** `isc-dhcp-server` (UDP portas 67/68)

## Parâmetros

- **Sub-rede:** `192.168.10.0` / máscara `255.255.255.0`
- **Faixa dinâmica:** `192.168.10.100` a `192.168.10.200` (excluindo `.1` e a faixa `.2–.49` reservada a servidores)
- **Gateway padrão (`option routers`):** `192.168.10.1`
- **Servidor DNS (`option domain-name-servers`):** `192.168.10.1`
- **Domínio (`option domain-name`):** `cardeal.local`

## Arquivos

| Arquivo | Destino na VM |
| :--- | :--- |
| `dhcpd.conf` | `/etc/dhcp/dhcpd.conf` |
| `isc-dhcp-server` | `/etc/default/isc-dhcp-server` (`INTERFACESv4="enp0s8"`, só a LAN) |
| `setup.sh` | instala o pacote, copia os arquivos e reinicia o serviço |

## Como aplicar

Rodar depois do [`gateway/setup.sh`](../gateway/README.md), com a placa da LAN já configurada em `192.168.10.1`.

```bash
cd dhcp
sudo ./setup.sh                # Windows (LAN = enp0s8)
sudo LAN=enp0s9 ./setup.sh     # Mac ARM
```

## Como testar

Ligar outra VM na rede interna `cardeal-lan` com a placa em DHCP (o `cliente`, por exemplo) e conferir nela:

```bash
ip -br addr        # IP entre 192.168.10.100 e .200
ip r               # default via 192.168.10.1
ping -c 3 8.8.8.8  # testa também o NAT do gw
```

Na `gw`, os empréstimos aparecem em:

```bash
cat /var/lib/dhcp/dhcpd.leases
journalctl -u isc-dhcp-server | grep DHCP
```

> Até o DNS estar configurado, a resolução de nomes no cliente não funciona (o DHCP já entrega `192.168.10.1` como DNS). Por isso o teste de internet é feito com `ping` direto para IP.
