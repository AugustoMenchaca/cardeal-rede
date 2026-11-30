---
title: "Projeto de Infraestrutura de Rede da Empresa Cardeal Ltda"
subtitle: "Relatório final"
author:
  - Augusto Menchaca
  - Pedro Izkovitz
date: "Pelotas, novembro de 2026"
lang: pt-BR
geometry: margin=2.5cm
fontsize: 11pt
header-includes:
  - \usepackage{float}
  - \floatplacement{figure}{H}
---

Universidade Federal de Pelotas, Centro de Desenvolvimento Tecnológico, Ciência da Computação, disciplina de Redes de Computadores.

# 1. Descrição da infraestrutura e topologia

O trabalho implementa a rede local da empresa fictícia Cardeal Ltda, com o domínio `cardeal.local`. Os funcionários conseguem trocar e-mails entre si, acessar a página da empresa, acessar arquivos compartilhados e navegar na internet.

A rede foi montada no VirtualBox com quatro máquinas virtuais. Três são servidores e uma é o cliente usado nos testes:

- `gw`: gateway com NAT, servidor DHCP e servidor DNS;
- `srv`: servidor web (Apache) e servidor de arquivos (Samba);
- `mail`: servidor de e-mail (Postfix para SMTP e Dovecot para IMAP);
- `cliente`: máquina com interface gráfica, com navegador, Thunderbird e Wireshark.

A `gw` tem duas placas de rede. A primeira fica em modo NAT do VirtualBox e faz o papel da WAN. A segunda fica em modo Rede Interna, com o nome `cardeal-lan`, e forma a LAN. As outras três VMs têm só uma placa, ligada na `cardeal-lan`, então todo o tráfego delas para fora passa pela `gw`.

![Topologia da rede](../topologia/topologia.png){width=85%}

# 2. Configuração das máquinas virtuais

| VM | Sistema | Memória | Disco | Placas de rede | Serviços |
|:--|:----|:--|:--|:------|:------|
| `gw` | Ubuntu Server 26.04.1 | 768 MB | 8 GB | NAT e Rede Interna | nftables, isc-dhcp-server, BIND9 |
| `srv` | Ubuntu Server 26.04.1 | 1 GB | 10 GB | Rede Interna | Apache, Samba |
| `mail` | Ubuntu Server 26.04.1 | 1 GB | 10 GB | Rede Interna | Postfix, Dovecot |
| `cliente` | Ubuntu 26.04.1 com Xfce | 2 GB | 15 GB | Rede Interna | Firefox, Thunderbird, Wireshark |

As VMs `srv` e `mail` foram montadas primeiro em um PC com Windows e a `gw` em um Mac. Como a Rede Interna do VirtualBox só existe entre VMs do mesmo computador, a montagem final foi feita toda no Mac (processador ARM, VirtualBox 7.2), usando a imagem do Ubuntu Server 26.04.1 LTS para arm64 e os mesmos scripts do repositório. Todas as VMs têm o usuário `aluno` para administração.

Cada serviço tem uma pasta no repositório com os arquivos de configuração e um `setup.sh` que instala o pacote, copia os arquivos, testa a sintaxe e reinicia o serviço.

**gw** (pastas `gateway/`, `dhcp/` e `dns/`)

- Rede (`01-gw.yaml`): placa da WAN por DHCP e placa da LAN com IP fixo `192.168.10.1/24`.
- Roteamento (`99-ip-forward.conf`): `net.ipv4.ip_forward = 1`.
- NAT (`nftables.conf`): regra de `masquerade` para o que sai da rede `192.168.10.0/24` pela WAN. No encaminhamento só é aceito o tráfego da LAN para a WAN e as respostas das conexões já abertas.
- DHCP (`dhcpd.conf`): faixa de `192.168.10.100` a `192.168.10.200`, máscara `255.255.255.0`, gateway e DNS `192.168.10.1`, domínio `cardeal.local`. O serviço escuta só na placa da LAN.
- DNS (`named.conf.options`, `named.conf.local`, `db.cardeal.local`, `db.192.168.10`): zona direta `cardeal.local`, zona reversa `10.168.192.in-addr.arpa` e encaminhamento dos nomes externos para o DNS do NAT do VirtualBox (`10.0.2.3`).

**srv** (pastas `web/` e `samba/`)

- Rede (`01-srv.yaml`): IP fixo `192.168.10.10/24`, gateway e DNS `192.168.10.1`.
- Apache: VirtualHost `www.cardeal.local` na porta 80, com a página em `/var/www/cardeal`.
- Samba: compartilhamentos `producao` e `projetos`, com acesso por grupo. O usuário `augusto` acessa os dois e o usuário `pedro` só o `projetos`.

**mail** (pasta `email/`)

- Rede (`01-mail.yaml`): IP fixo `192.168.10.20/24`, gateway e DNS `192.168.10.1`.
- Postfix: `myhostname = mail.cardeal.local`, `mydomain = cardeal.local`, entrega em `Maildir` e aceita envio da rede `192.168.10.0/24`.
- Dovecot: IMAP na porta 143, sem TLS, lendo o mesmo `Maildir`.
- Contas: `augusto@cardeal.local` e `pedro@cardeal.local` (usuários do próprio Linux).

**cliente** (pasta `cliente/`)

- Rede por DHCP. O `setup.sh` instala Wireshark, `dig`, `smbclient`, `curl`, Firefox e Thunderbird.
- No Thunderbird foram configuradas as duas contas, com IMAP em `mail.cardeal.local:143` e SMTP em `mail.cardeal.local:25`, sem criptografia.

# 3. Endereçamento IP

| Item | Endereço |
|:-----|:------|
| Rede interna `cardeal-lan` | `192.168.10.0/24` (máscara `255.255.255.0`) |
| `gw` (gateway, DHCP e DNS) | `192.168.10.1` |
| `srv` (`www` e `arquivos`) | `192.168.10.10` |
| `mail` | `192.168.10.20` |
| Reservado para servidores | `192.168.10.2` a `192.168.10.49` |
| Faixa dinâmica do DHCP | `192.168.10.100` a `192.168.10.200` |
| WAN da `gw` (NAT do VirtualBox) | `10.0.2.15/24` |

Registros da zona `cardeal.local`:

| Nome | Tipo | Valor |
|:-----|:--|:------|
| `cardeal.local` | NS | `gw.cardeal.local` |
| `cardeal.local` | MX | `10 mail.cardeal.local` |
| `gw` | A | `192.168.10.1` |
| `srv` | A | `192.168.10.10` |
| `mail` | A | `192.168.10.20` |
| `www` | CNAME | `srv` |
| `arquivos` | CNAME | `srv` |

A zona reversa tem os registros PTR de `.1`, `.10` e `.20`.

# 4. Testes realizados

Os testes foram feitos na VM `cliente`, seguindo o roteiro de `cliente/CHECKLIST_TESTES.md`.

**DHCP.** O cliente recebeu endereço da faixa dinâmica, a rota padrão e o DNS:

```
$ ip -br addr show enp0s8
enp0s8  UP  192.168.10.100/24
$ ip route
default via 192.168.10.1 dev enp0s8 proto dhcp src 192.168.10.100
$ resolvectl status enp0s8
       DNS Servers: 192.168.10.1
        DNS Domain: cardeal.local
```

**DNS.** Resolução direta, MX, reversa e de nome externo:

```
$ dig +noall +answer www.cardeal.local mail.cardeal.local
www.cardeal.local.   86400 IN CNAME srv.cardeal.local.
srv.cardeal.local.   86400 IN A     192.168.10.10
mail.cardeal.local.  86400 IN A     192.168.10.20
$ dig +noall +answer cardeal.local MX
cardeal.local.       86400 IN MX    10 mail.cardeal.local.
$ dig +noall +answer -x 192.168.10.20
20.10.168.192.in-addr.arpa. 86400 IN PTR mail.cardeal.local.
$ dig +noall +answer example.com
example.com.         233   IN A     172.66.147.243
```

**Internet pelo gateway.** O cliente alcança endereços e sites externos, e na placa WAN da `gw` (no Mac é a `enp0s8`) o pacote aparece com o IP de origem já trocado pelo NAT (`10.0.2.15` no lugar de `192.168.10.100`):

```
cliente$ ping -c 3 8.8.8.8
3 packets transmitted, 3 received, 0% packet loss
cliente$ curl -sI https://www.ufpel.edu.br
HTTP/1.1 301 Moved Permanently
gw$ sudo tcpdump -ni enp0s8 icmp
IP 10.0.2.15 > 8.8.8.8: ICMP echo request, id 15830, seq 1
IP 8.8.8.8 > 10.0.2.15: ICMP echo reply, id 15830, seq 1
```

Depois de reiniciar a `gw`, o `ip_forward`, o `nftables`, o `isc-dhcp-server` e o `named` continuaram ativos.

**Servidor web.** A página abre em `http://www.cardeal.local` no Firefox (Figura 2) e o `curl` retorna 200:

```
$ curl -sI http://www.cardeal.local/
HTTP/1.1 200 OK
Server: Apache/2.4.66 (Ubuntu)
```

![Página da empresa aberta no cliente](imagens/pagina-web.png){width=80%}

**Servidor de arquivos.** Listagem, envio e leitura de arquivo com o `smbclient`, e o acesso negado para quem não é do grupo:

```
$ smbclient -L //arquivos.cardeal.local -U augusto
    producao   Disk   Controle de producao
    projetos   Disk   Gerenciamento de projetos
$ smbclient //arquivos.cardeal.local/projetos -U pedro \
    -c "put relatorio-producao.txt; ls; get relatorio-producao.txt copia.txt"
putting file relatorio-producao.txt as \relatorio-producao.txt
getting file \relatorio-producao.txt of size 29 as copia.txt
$ smbclient //arquivos.cardeal.local/producao -U pedro -c "ls"
tree connect failed: NT_STATUS_ACCESS_DENIED
```

**E-mail.** Pelo Thunderbird, a conta `augusto@cardeal.local` enviou uma mensagem para `pedro@cardeal.local`, e ela apareceu na caixa de entrada do `pedro` (Figura 3). Depois o `pedro` respondeu a mensagem e a resposta chegou na caixa de entrada do `augusto`, então a troca funciona nos dois sentidos.

![Mensagem recebida na conta pedro@cardeal.local](imagens/thunderbird.png){width=80%}

# 5. Protocolos utilizados

| Serviço | Aplicação | Transporte | Rede |
|:--------|:-----|:---------|:---|
| Atribuição de endereço | DHCP | UDP, portas 67 (servidor) e 68 (cliente) | IPv4 |
| Resolução de nomes | DNS | UDP, porta 53 | IPv4 |
| Página web | HTTP | TCP, porta 80 | IPv4 |
| Arquivos compartilhados | SMB | TCP, porta 445 | IPv4 |
| Envio de e-mail | SMTP | TCP, porta 25 | IPv4 |
| Leitura de e-mail | IMAP | TCP, porta 143 | IPv4 |
| Acesso à internet | HTTP, HTTPS e DNS | TCP e UDP | IPv4, com NAT na `gw` |

Em todos os casos a camada de rede é o IP. Para um cliente receber endereço, por exemplo, são usados o DHCP, o UDP e o IP. Para abrir a página são usados o DNS (sobre UDP e IP) para descobrir o endereço e depois o HTTP (sobre TCP e IP).

Abaixo da camada de rede, dentro da LAN, aparece também o ARP, que liga um endereço IP ao endereço MAC da placa. Na captura do e-mail ele aparece nos pacotes 177 e 178, em que o cliente confirma o MAC do gateway `192.168.10.1`. Na captura do DHCP aparece ainda o ICMP: antes de oferecer um endereço, o servidor DHCP manda um ping para ele, para ter certeza de que está livre.

# 6. Capturas com o Wireshark e análise

As quatro capturas foram feitas na VM `cliente`, na placa `enp0s8`, e estão na pasta `wireshark/`.

## 6.1 DHCP (`dhcp.pcapng`)

A captura foi feita enquanto o cliente soltava o endereço e pedia de novo (`sudo networkctl reconfigure enp0s8`). Filtro usado: `dhcp`.

![Troca de mensagens do DHCP](imagens/wireshark-dhcp.png){width=100%}

| Pacote | Mensagem | IP de origem | IP de destino | Portas |
|:--|:-----|:------|:------|:---|
| 1 | Release | `192.168.10.100` | `192.168.10.1` | 68 para 67 |
| 2 | Discover | `0.0.0.0` | `255.255.255.255` | 68 para 67 |
| 6 | Offer | `192.168.10.1` | `192.168.10.100` | 67 para 68 |
| 8 | Request | `0.0.0.0` | `255.255.255.255` | 68 para 67 |
| 9 | ACK | `192.168.10.1` | `192.168.10.100` | 67 para 68 |

No Release o cliente ainda tem o endereço, então usa ele como origem. No Discover e no Request o cliente não tem IP, por isso a origem é `0.0.0.0` e o destino é o broadcast `255.255.255.255` (no Ethernet, `ff:ff:ff:ff:ff:ff`). O Offer e o ACK saem do servidor `192.168.10.1` direto para o endereço que está sendo entregue, `192.168.10.100`, usando o MAC do cliente. O Offer e o ACK trazem a máscara `255.255.255.0`, o gateway `192.168.10.1`, o DNS `192.168.10.1`, o domínio `cardeal.local` e o tempo de empréstimo de 600 segundos, que são os valores do `dhcpd.conf`.

## 6.2 DNS (`dns.pcapng`)

A captura foi feita durante o comando `dig www.cardeal.local`. Filtro usado: `dns`.

![Consulta e resposta do DNS](imagens/wireshark-dns.png){width=100%}

- **Nome da consulta:** `www.cardeal.local`, tipo A (pacote 1, de `192.168.10.100` para `192.168.10.1`, UDP porta 53).
- **Servidor que respondeu:** `192.168.10.1`, a VM `gw` (pacote 2). A resposta diz que `www.cardeal.local` é um CNAME de `srv.cardeal.local`, que tem o endereço `192.168.10.10`. A flag *Authoritative* vem marcada, porque o servidor é o dono da zona.

## 6.3 HTTP (`http.pcapng`)

A captura foi feita ao abrir `http://www.cardeal.local` no Firefox. Filtro usado: `tcp.port == 80`.

![Conexão TCP e GET do HTTP](imagens/wireshark-http.png){width=100%}

- **Estabelecimento da conexão TCP:** pacotes 6, 7 e 8. O cliente `192.168.10.100` manda o SYN para a porta 80 de `192.168.10.10`, o servidor responde com SYN, ACK e o cliente confirma com ACK.
- **GET:** pacote 9, `GET / HTTP/1.1` com o cabeçalho `Host: www.cardeal.local`. O servidor responde no pacote 11 com `HTTP/1.1 200 OK`.
- **URL que aparece na mensagem:** `http://www.cardeal.local/` (campo *Full request URI*).

Em seguida o navegador pede sozinho o `/favicon.ico` e recebe 404, porque a página não tem ícone. A conexão é fechada nos pacotes 16 a 18, com FIN, ACK dos dois lados.

## 6.4 E-mail (`email.pcapng`)

A captura foi feita desde a abertura do Thunderbird até a leitura da mensagem pelo destinatário. Filtro usado na figura: `tcp.port == 25`.

![Sessão SMTP do envio da mensagem](imagens/wireshark-email.png){width=100%}

O envio usa o protocolo SMTP, sobre TCP, na porta 25 do servidor `192.168.10.20`:

| Pacote | Sentido | Conteúdo |
|:--|:-----|:-----------|
| 179 a 181 | cliente e servidor | SYN, SYN ACK e ACK (conexão TCP) |
| 182 | servidor para cliente | `220 mail.cardeal.local ESMTP Postfix (Ubuntu)` |
| 184 | cliente para servidor | `EHLO [192.168.10.100]` |
| 187 | cliente para servidor | `MAIL FROM:<augusto@cardeal.local>` |
| 189 | cliente para servidor | `RCPT TO:<pedro@cardeal.local>` |
| 191 | cliente para servidor | `DATA` |
| 193 e 194 | cliente para servidor | cabeçalhos e texto da mensagem |
| 196 | servidor para cliente | `250 2.0.0 Ok: queued` |
| 240 e 241 | cliente e servidor | `QUIT` e `221 2.0.0 Bye` |

**Quem iniciou a comunicação:** a troca de mensagens começa pelo SMTP, e quem abre a conexão é o cliente (`192.168.10.100`, o Thunderbird), que manda o SYN no pacote 179. Já dentro do SMTP, a primeira mensagem é do servidor, que se apresenta com o código `220` no pacote 182, e só depois o cliente manda o `EHLO`.

A mesma captura mostra o IMAP, na porta 143 (filtro `imap`). No começo o Thunderbird faz o login das duas contas. Depois do envio ele grava uma cópia na pasta de enviados do `augusto` (`append "Sent"`, pacote 201). No pacote 211 o servidor avisa a conta do `pedro` que chegou mensagem (`* 1 EXISTS`) e o Thunderbird busca o conteúdo com `UID fetch` (pacotes 222 a 230). Como não há TLS, o texto da mensagem aparece legível tanto no SMTP quanto no IMAP.

# 7. Justificativas das decisões

- **Três VMs servidoras e uma cliente.** DHCP e DNS ficaram junto com o gateway porque todo cliente precisa deles assim que entra na rede, como acontece em um roteador comum. Web e Samba ficaram juntos por serem serviços simples e voltados ao usuário. O e-mail ficou separado porque envolve dois programas e contas de usuário, e separado fica mais fácil de configurar e de ver o tráfego. O cliente não conta entre as três VMs mínimas, pois serve só para os testes.
- **Serviços acessíveis só pela LAN.** A problemática fala em atender também a demanda externa, mas todos os requisitos listados são internos (o e-mail, por exemplo, é descrito como serviço interno). Por isso os serviços respondem apenas na rede interna, e a ligação com a rede externa é a saída dos funcionários para a internet pelo gateway.
- **Ubuntu Server no lugar do Debian 12 da proposta.** O grupo tem mais prática com o Ubuntu. Os servidores não têm interface gráfica para gastar menos memória.
- **Rede Interna do VirtualBox.** Nesse modo o VirtualBox não roda DHCP próprio, então não há conflito com o nosso servidor, e as VMs só saem para a internet pela `gw`.
- **Rede `192.168.10.0/24`.** Não coincide com a rede do NAT do VirtualBox (`10.0.2.0/24`) nem com as redes de casa mais comuns (`192.168.0.0/24` e `192.168.1.0/24`).
- **Faixa do DHCP de .100 a .200.** Deixa os endereços baixos para os servidores, que usam IP fixo.
- **`www` e `arquivos` como CNAME de `srv`.** Se o servidor mudar de endereço, só um registro A precisa ser alterado.
- **Serviços sem criptografia (HTTP, SMTP e IMAP).** Não seria adequado em uma empresa real, mas permite ler os protocolos no Wireshark, que é o objetivo do trabalho.
- **Samba com dois compartilhamentos e acesso por grupo.** Mostra o controle de acesso: o mesmo usuário entra em um compartilhamento e é negado no outro.
- **768 MB de memória na `gw`** (a proposta previa 512 MB) e **10 GB de disco na `mail`** (previa 8 GB). Os motivos estão na seção 8.

# 8. Dificuldades encontradas e soluções

- **Instalador do Ubuntu travando com 1 GB.** Na instalação pela ISO o instalador do Ubuntu 26.04 travava com 1024 MB de memória. Foi preciso aumentar a memória durante a instalação e voltar para 1 GB depois.
- **`gw` não ligava com 512 MB.** Com 512 MB o Ubuntu 26.04 dava *kernel panic* por falta de memória no boot. Com 768 MB a VM liga e sobra memória com os três serviços rodando.
- **VMs em computadores diferentes.** Um integrante usa Windows e o outro um Mac com processador ARM, e uma VM exportada de um não roda no outro. A solução foi manter tudo em scripts no git e montar as quatro VMs em um só computador, rodando os mesmos scripts.
- **Nome das placas de rede.** No VirtualBox do Windows as placas aparecem como `enp0s3` e `enp0s8`, e no Mac ARM como `enp0s8` e `enp0s9`. Os scripts da `gw` passaram a receber os nomes pelas variáveis `WAN` e `LAN`. Na `srv` e na `mail`, que têm uma placa só, o nome foi trocado direto no arquivo de rede (`enp0s3` no Windows e `enp0s8` no Mac).
- **Dovecot 2.4.** O Ubuntu 26.04 instala o Dovecot 2.4, que mudou o formato da configuração em relação ao 2.3 (por exemplo `mail_driver` e `mail_path` no lugar de `mail_location`). O arquivo `dovecot-cardeal.conf` foi escrito para a versão nova.
- **Caixa de entrada do IMAP.** O login no IMAP funcionava, mas abrir a caixa de entrada dava erro de permissão, porque o padrão do Ubuntu aponta a INBOX para `/var/mail` e o Postfix entrega em `~/Maildir`. Foi resolvido com `mail_inbox_path = ~/Maildir`.
- **Domínio do Postfix.** A instalação gravou o domínio como `mailcardeal.local`. O `setup.sh` corrige com `postconf -e`.
- **Domínio `.local` e mDNS.** A proposta previa problema para resolver nomes `.local` no cliente, por causa do mDNS. Nos testes isso não aconteceu: mesmo com o `mdns4_minimal` no `/etc/nsswitch.conf`, o `www.cardeal.local` foi resolvido pelo DNS, porque o mDNS só trata nomes com um nível antes do `.local` (como `cliente.local`). O `dig` apenas mostra um aviso de que `.local` é reservado para mDNS.
- **`dig` mostrando `127.0.0.53`.** No Ubuntu o `dig` mostra como servidor o `127.0.0.53`, que é o resolvedor local (systemd-resolved) repassando a consulta. Na captura o pacote aparece indo para `192.168.10.1`, e com `dig @192.168.10.1` o servidor aparece direto.
- **Renovação do DHCP.** A ideia era usar `dhclient -r` e `dhclient`, mas no Ubuntu 26.04 quem cuida do DHCP é o systemd-networkd. O comando `networkctl reconfigure` solta o endereço e pede de novo, gerando as mensagens Release, Discover, Offer, Request e ACK.
- **IMAP ilegível na primeira captura.** O Thunderbird ativa a compressão do IMAP (`COMPRESS=DEFLATE`) quando o servidor oferece, e os comandos apareciam embaralhados no Wireshark. A compressão foi desligada no editor de configurações do Thunderbird (opção `use_compress_deflate`) e a captura foi refeita.
- **Tráfego a mais do Firefox.** Ao digitar o endereço, o Firefox consultava sugestões de busca na internet, o que enchia a captura do HTTP. As sugestões foram desligadas antes de capturar de novo.

# 9. Conclusão

A infraestrutura pedida foi implementada por completo. O cliente recebe endereço, gateway e DNS pelo DHCP, resolve os nomes do domínio `cardeal.local`, abre a página da empresa, acessa os arquivos pelo SMB, troca e-mails entre contas do domínio e navega na internet pelo gateway. As capturas mostram o funcionamento do DHCP, do DNS, do HTTP e do SMTP, com os protocolos de transporte e de rede usados por cada um, e todos os scripts de configuração estão no repositório.
