# Infraestrutura de Rede — Cardeal Ltda

Projeto prático da disciplina de **Redes de Computadores** (CDTec / UFPel) para implantação de uma infraestrutura LAN completa para a empresa hipotética **Cardeal Ltda** (`cardeal.local`).

- **Integrantes:** Augusto Menchaca (`@AugustoMenchaca`) e Pedro Izkovitz (`@pedroizk`)
- **Documentos de referência:**
  - Enunciado: [`docs/Trabalho Infraestrutura.pdf`](docs/Trabalho%20Infraestrutura.pdf)
  - Proposta inicial: [`docs/Trabalho_Redes_Cardeal.pdf`](docs/Trabalho_Redes_Cardeal.pdf)

## Arquitetura das VMs (VirtualBox — Ubuntu Server)

| VM | Recursos | Interfaces VirtualBox | IP LAN | Serviços | Responsável |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `gw` | 768 MB / 8 GB (headless) | Adapter 1: NAT (WAN)<br>Adapter 2: Rede Interna (`cardeal-lan`) | `192.168.10.1/24` | Gateway/NAT (`nftables`), DHCP (`isc-dhcp-server`), DNS (`BIND9`) | Pedro |
| `srv` | 1 GB / 10 GB (headless) | Adapter 1: Rede Interna (`cardeal-lan`) | `192.168.10.10/24` | Web (`Apache` — HTTP/80), Arquivos (`Samba` — SMB/445) | Augusto |
| `mail` | 1 GB / 10 GB (headless) | Adapter 1: Rede Interna (`cardeal-lan`) | `192.168.10.20/24` | E-mail (`Postfix` — SMTP/25, `Dovecot` — IMAP/143) | Augusto |
| `cliente` | 2 GB / 15 GB (GUI) | Adapter 1: Rede Interna (`cardeal-lan`) | DHCP (`.100–.200`) | Navegador, Thunderbird, Wireshark, testes e capturas | Ambos |

> Serviços rodam em texto claro (HTTP, SMTP, IMAP) para permitir inspeção legível dos pacotes no Wireshark, conforme definido na proposta.

## Plano de Endereçamento IP

- **Rede interna (`cardeal-lan`):** `192.168.10.0/24` (máscara `255.255.255.0`)
- **WAN (`gw` via NAT do VirtualBox):** `10.0.2.0/24` (típico `10.0.2.15`)
- **Gateway / DNS / DHCP:** `192.168.10.1`
- **Faixa reservada para servidores:** `192.168.10.2` a `192.168.10.49`
  - `srv.cardeal.local` (`www`, `arquivos`): `192.168.10.10`
  - `mail.cardeal.local` (`MX`): `192.168.10.20`
- **Faixa dinâmica (DHCP):** `192.168.10.100` a `192.168.10.200`

## Estrutura do Repositório

```text
.
├── docs/          # Enunciado oficial e proposta de implementação (PDFs)
├── topologia/     # Diagrama da rede (topologia.png + arquivo fonte)
├── gateway/       # Configuração de interfaces, ip_forward e NAT (nftables)
├── dhcp/          # Configuração do isc-dhcp-server e scripts da VM gw
├── dns/           # Configuração do BIND9 (zonas direta, reversa e forwarders)
├── web/           # VirtualHost Apache, página da empresa e scripts da VM srv
├── samba/         # Configuração do Samba (smb.conf) e scripts de compartilhamento
├── email/         # Configuração do Postfix + Dovecot e scripts da VM mail
├── cliente/       # Programas da VM cliente e checklist de testes
├── wireshark/     # Capturas obrigatórias (.pcapng) e guia de análise
└── relatorio/     # Relatório final (fonte e PDF) e diário de bordo
```

## Ordem de Implementação

1. Criar as 4 VMs (Ubuntu Server nos servidores e Ubuntu com GUI no cliente) no VirtualBox e instalar os pacotes necessários ainda com placa em modo NAT (antes de isolar na `cardeal-lan`).
2. Configurar a rede estática e o roteamento/NAT em [`gateway/`](gateway/README.md) (`gw`).
3. Configurar o servidor DHCP em [`dhcp/`](dhcp/README.md) (`gw`).
4. Configurar o servidor DNS em [`dns/`](dns/README.md) (`gw`) e validar resolução direta, reversa e externa.
5. Configurar Apache e Samba em [`web/`](web/README.md) e [`samba/`](samba/README.md) (`srv`).
6. Configurar Postfix e Dovecot em [`email/`](email/README.md) (`mail`) após DNS (`MX`) validado.
7. Executar os testes em [`cliente/CHECKLIST_TESTES.md`](cliente/CHECKLIST_TESTES.md), salvar as capturas em [`wireshark/`](wireshark/README.md) e consolidar o relatório em [`relatorio/relatorio.tex`](relatorio/relatorio.tex) (PDF em [`relatorio/relatorio.pdf`](relatorio/relatorio.pdf)).

> **Dica de segurança:** tirar snapshot das VMs no VirtualBox antes de cada etapa concluída e versionar todos os arquivos de configuração e scripts neste repositório.
