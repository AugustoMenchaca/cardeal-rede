# Projeto de Infraestrutura de Rede — Cardeal Ltda

- **Instituição:** Universidade Federal de Pelotas (UFPel) — Centro de Desenvolvimento Tecnológico (CDTec)
- **Disciplina:** Redes de Computadores
- **Autores:** Augusto Menchaca e Pedro Izkovitz
- **Data:** *(preencher)*

---

## 1. Descrição da Infraestrutura Implementada e Topologia *(Item 3.a)*

*(Descrever o cenário da Cardeal Ltda, o domínio `cardeal.local`, os serviços providos na LAN e o acesso à internet via NAT.)*

![Topologia da Rede](../topologia/topologia.png)

## 2. Configuração das Máquinas Virtuais *(Item 3.b)*

| VM | Sistema Operacional | RAM | Disco | Interfaces VirtualBox | Serviços |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `gw` | Ubuntu Server (sem GUI) | 768 MB | 8 GB | NAT (WAN) + Rede Interna (`cardeal-lan`) | Gateway/NAT (`nftables`), DHCP (`isc-dhcp-server`), DNS (`BIND9`) |
| `srv` | Ubuntu Server (sem GUI) | 1 GB | 10 GB | Rede Interna (`cardeal-lan`) | Apache (HTTP), Samba (SMB) |
| `mail` | Ubuntu Server (sem GUI) | 1 GB | 10 GB | Rede Interna (`cardeal-lan`) | Postfix (SMTP), Dovecot (IMAP) |
| `cliente` | Ubuntu (GUI) | 2 GB | 15 GB | Rede Interna (`cardeal-lan`) | Navegador, Thunderbird, Wireshark, testes |

*(Detalhar configurações relevantes de cada VM e referenciar os scripts/arquivos nas pastas `gateway/`, `dhcp/`, `dns/`, `web/`, `samba/`, `email/` e `cliente/`.)*

## 3. Endereçamento IP Utilizado *(Item 3.c)*

- **Sub-rede LAN (`cardeal-lan`):** `192.168.10.0/24` (máscara `255.255.255.0`)
- **WAN (`gw`):** NAT do VirtualBox (`10.0.2.0/24`)
- **Servidores (IP estático — faixa reservada `.2` a `.49`):**
  - `gw.cardeal.local`: `192.168.10.1`
  - `srv.cardeal.local` (`www`, `arquivos`): `192.168.10.10`
  - `mail.cardeal.local` (`MX`): `192.168.10.20`
- **Faixa dinâmica DHCP:** `192.168.10.100` a `192.168.10.200`

## 4. Testes Realizados *(Item 3.d)*

*(Registrar os testes executados e evidências de funcionamento de cada serviço:)*
- Obtenção de IP, gateway e DNS via DHCP (`dhclient`, `ip a`, `ip r`, `/etc/resolv.conf`).
- Resolução de nomes internos, registro `MX`, zona reversa e nomes externos (`dig`).
- Acesso à página interna `http://www.cardeal.local` e navegação externa (NAT).
- Acesso e leitura/escrita no compartilhamento SMB (`smbclient`).
- Envio e recebimento de e-mail entre contas `@cardeal.local` (Thunderbird).

## 5. Protocolos Utilizados (Camada de Aplicação até Camada de Rede) *(Item 3.e)*

| Serviço | Camada de Aplicação | Camada de Transporte (Porta) | Camada de Rede | Observações |
| :--- | :--- | :--- | :--- | :--- |
| Atribuição de IP | DHCP | UDP (67 servidor / 68 cliente) | IPv4 | Fluxo DORA (`0.0.0.0 -> 255.255.255.255` inicial) |
| Resolução de nomes | DNS | UDP (53) *(TCP 53 fallback/zona)* | IPv4 | Zona `cardeal.local`, reversa e forwarder |
| Página Web | HTTP | TCP (80) | IPv4 | Texto claro para inspeção |
| Arquivos compartilhados | SMB | TCP (445) | IPv4 | Samba em `arquivos.cardeal.local` |
| Envio de e-mail | SMTP | TCP (25) | IPv4 | Postfix em `mail.cardeal.local` |
| Leitura de e-mail | IMAP | TCP (143) | IPv4 | Dovecot em `mail.cardeal.local` |
| Acesso à internet | HTTP/HTTPS/DNS (externo) | TCP / UDP | IPv4 (NAT) | Encaminhamento + masquerade no `gw` |

*(Complementar com o papel do ARP na resolução de IP para endereço MAC na LAN.)*

## 6. Capturas Realizadas com o Wireshark e Análise *(Itens 3.f e 3.g)*

### 6.1 DHCP (`wireshark/dhcp.pcapng`)
- *(Inserir screenshot / frames da troca Discover, Offer, Request, Ack)*
- **IP de origem e destino de cada mensagem:** *(preencher com base na captura real)*

### 6.2 DNS (`wireshark/dns.pcapng`)
- *(Inserir screenshot / frames da consulta e resposta)*
- **Nome consultado:** *(ex.: `www.cardeal.local`)*
- **Servidor que respondeu:** *(ex.: `192.168.10.1`)*

### 6.3 HTTP (`wireshark/http.pcapng`)
- *(Inserir screenshot / frames do 3-way handshake TCP + requisição GET)*
- **URL exibida na mensagem:** *(preencher com host + caminho capturados)*

### 6.4 E-mail (`wireshark/email.pcapng`)
- *(Inserir screenshot / frames da sessão SMTP/IMAP)*
- **Qual parte iniciou a comunicação:** *(detalhar os frames reais: cliente inicia o 3-way handshake TCP; na camada de aplicação SMTP o servidor envia a primeira mensagem com banner `220`)*

## 7. Justificativas das Decisões Tomadas *(Item 3.h)*

*(Expandir a partir da proposta inicial:)*
- Ubuntu Server no lugar do Debian 12 citado na proposta inicial: o grupo tem maior conhecimento do Ubuntu.
- Disco de 10 GB na `mail` (e não 8 GB): para dar mais folga de espaço.
- 768 MB de memória na `gw` (e não 512 MB): com 512 MB o Ubuntu 26.04 dá kernel panic por falta de memória no boot.
- Escolha do Ubuntu Server sem GUI nos servidores e distribuição em 3 VMs servidoras + 1 cliente GUI.
- Agrupamento de Gateway + DHCP + DNS em `gw`, Web + Samba em `srv` e isolamento do E-mail em `mail`.
- Uso do modo Rede Interna do VirtualBox para evitar conflito com DHCP nativo do hypervisor.
- Escolha da sub-rede `192.168.10.0/24` para evitar sobreposição com `10.0.2.0/24` (NAT VirtualBox) e redes domésticas.
- Uso de protocolos em texto claro (HTTP, SMTP, IMAP) estritamente para viabilizar a inspeção pedagógica no Wireshark.

## 8. Dificuldades Encontradas e Soluções Adotadas *(Item 3.i)*

*(Registrar o que de fato ocorreu na implementação e como foi resolvido — ex.: conflito `.local`/mDNS no cliente, instalação de pacotes antes de isolar da WAN, persistência de `nftables`/`ip_forward` no reboot, alinhamento Maildir entre Postfix e Dovecot, sintaxe de zonas BIND9.)*

## 9. Conclusão

*(Síntese dos resultados alcançados frente aos requisitos da Cardeal Ltda.)*
