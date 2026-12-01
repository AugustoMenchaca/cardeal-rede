# Diário de bordo: VMs `mail` e `srv` (Augusto)

Registro do que foi feito, decidido e encontrado de problema na implementação das VMs `mail` e `srv`. Serviu de material para o relatório (`relatorio/relatorio.pdf`, seções 2, 7 e 8).

Estas VMs foram montadas primeiro em um PC com Windows. A montagem final das quatro VMs foi feita em um só computador (Mac), com os mesmos scripts do repositório, como está na seção 2 do relatório.

## 1. VM `mail`

- **Datas:** 22/11/2026 (criação e instalação) e 30/11/2026 (serviços e rede)
- **Responsável:** Augusto Menchaca

### 1.1 O que foi feito

1. Leitura do enunciado (`docs/Trabalho Infraestrutura.pdf`) e da proposta inicial (`docs/Trabalho_Redes_Cardeal.pdf`) e revisão da estrutura do repositório.
2. Estudo do papel de cada VM e do mapa de protocolos (aplicação, transporte e rede) de cada serviço.
3. Instalação do VirtualBox no Windows e download da ISO `ubuntu-26.04.1-live-server-amd64.iso` (2,73 GB).
4. Criação da VM `mail` e instalação do Ubuntu Server 26.04.1 LTS, em português, com o servidor OpenSSH.
5. Regra de redirecionamento de porta do SSH no adaptador NAT: host `2223` para convidado `22`.
6. Instalação do Postfix 3.10.6 e do Dovecot 2.4.2 e configuração com `email/setup.sh` e `email/dovecot-cardeal.conf`. O script cria as contas `augusto` e `pedro`, testa o envio (SMTP) e a leitura (IMAP) e grava `email/main.cf`.
7. IP fixo `192.168.10.20/24` com `email/01-mail.yaml` e `email/rede.sh`, e troca da placa para a Rede Interna `cardeal-lan`.

### 1.2 Configuração (item 3.b)

| Item | Valor |
| :--- | :--- |
| Nome da VM e hostname | `mail` |
| Sistema operacional | Ubuntu Server 26.04.1 LTS (sem interface gráfica) |
| Tipo reconhecido pelo VirtualBox | Ubuntu 25.04 (Plucky Puffin) 64 bits (o VirtualBox ainda não tem a 26.04 na lista) |
| Processadores | 1 |
| Memória | 1024 MB (a instalação precisou de mais, ver 1.4) |
| Disco | 10 GB, alocação dinâmica (`mail.vdi`) |
| Inicialização | BIOS (EFI desmarcado) |
| Rede na fase A | Adaptador 1 em NAT, IP `10.0.2.15`, interface `enp0s3` |
| Rede na fase B | Adaptador 1 em Rede Interna `cardeal-lan`, IP fixo `192.168.10.20/24`, gateway e DNS `192.168.10.1` |
| Usuário de administração | `aluno` |
| Uso do disco após a instalação | 56,2% de 8,02 GB na raiz `/` (o Ubuntu usou 8 GB dos 10 GB com LVM) |

### 1.3 Decisões e motivos (item 3.h)

| Decisão | Motivo |
| :--- | :--- |
| Ubuntu Server no lugar do Debian 12 da proposta inicial | Maior conhecimento do grupo sobre o Ubuntu. Registrado na seção 7 do relatório |
| Disco de 10 GB em vez de 8 GB | Para dar mais folga. O Ubuntu usa o disco com LVM e a instalação ocupou mais da metade de 8 GB. Com alocação dinâmica, o espaço não é ocupado de uma vez no PC |
| Construir em duas fases (A: NAT, B: Rede Interna) | Na fase A a VM tem internet para instalar pacotes e é acessada por SSH. Na fase B ela entra na `cardeal-lan` com IP fixo |
| Porta `2223` do host para a `22` da VM | Evita conflito com a porta 22 do Windows e deixa a 2222 livre para a `srv` |

### 1.4 Dificuldades e soluções (item 3.i)

| Problema | O que aconteceu | Solução |
| :--- | :--- | :--- |
| Instalador do Ubuntu 26.04 travou | Com 1024 MB de memória o instalador ficou em `connecting...` e depois mostrou `waiting for cloud-init...` e `generating crash report`, fechando a tela do instalador | Aumentar a memória durante a instalação (2048 MB). Depois de instalada, a VM roda bem com 1024 MB (`free -h`: 956 MiB totais, 756 MiB disponíveis) |
| Dovecot 2.4 em vez do 2.3 | O Ubuntu 26.04 instala o Dovecot 2.4.2, que tem outro formato de configuração (`mail_driver` e `mail_path` no lugar de `mail_location`, blocos `passdb pam` e `userdb passwd`) | `email/dovecot-cardeal.conf` escrito para a 2.4, validado com `doveconf -n` |
| Domínio do Postfix gravado errado | O instalador juntou o hostname `mail` com `cardeal.local` e gravou `mailcardeal.local` em `/etc/mailname` e em `mydestination` | `email/setup.sh` regrava com `postconf -e` (`myhostname = mail.cardeal.local`, `mydomain = cardeal.local`) |
| Login IMAP funcionava, mas `select inbox` dava erro | O log do Dovecot mostrou `Failed to autocreate mailbox: Permission denied`. O Ubuntu define `mail_inbox_path = /var/mail/%{user}`, onde o usuário não tem permissão, enquanto o Postfix entrega em `~/Maildir` | `mail_inbox_path = ~/Maildir` no `dovecot-cardeal.conf`. Depois disso o IMAP retornou `1 EXISTS` |
| Teste de IMAP do `setup.sh` falhava | A resposta do servidor vinha só com `Waiting for authentication process`: logo depois do restart a autenticação do Dovecot demora alguns segundos, e o `nc -q1` fechava a conexão antes | O teste mantém a conexão aberta por 4 s e tenta até 5 vezes. A configuração do Dovecot estava correta |
| Script sem permissão de executar | O `scp` do Windows não preserva o bit de execução: `Permission denied` ao rodar `./setup.sh` | Rodar com `sudo bash setup.sh` |
| `scp` com `Permission denied` ao copiar de novo | Os arquivos que já existiam foram sobrescritos, mas os novos (`01-mail.yaml`, `rede.sh`) não foram criados, e o `main.cf` falhou por ser do `root` (gravado pelo `setup.sh` com `sudo`). A pasta copiada do Windows ficou sem permissão de escrita | Apagar a pasta na VM (`sudo rm -rf ~/email`) antes de copiar de novo |

## 2. VM `srv`

- **Data:** 30/11/2026
- **Responsável:** Augusto Menchaca

### 2.1 Configuração (item 3.b)

| Item | Valor |
| :--- | :--- |
| Nome da VM e hostname | `srv` |
| Como foi criada | Clone completo do snapshot `ubuntu-instalado` da `mail`, com novos endereços MAC |
| Sistema operacional | Ubuntu Server 26.04.1 LTS (sem interface gráfica) |
| Recursos | 1 GB de RAM, disco de 10 GB (herdados da `mail`) |
| Rede na fase A | Adaptador 1 em NAT, SSH pela porta `2222` do host para a `22` da VM |
| Rede na fase B | Rede Interna `cardeal-lan`, IP fixo `192.168.10.10/24` (`web/01-srv.yaml` e `web/rede.sh`) |
| Serviços | Apache 2.4 (HTTP, TCP 80) e Samba 4.23 (SMB, TCP 445), com `web/setup.sh` e `samba/setup.sh` |

### 2.2 Decisões e motivos (item 3.h)

| Decisão | Motivo |
| :--- | :--- |
| Clonar a `mail` em vez de reinstalar o Ubuntu | A base limpa (`ubuntu-instalado`) já estava pronta. Evita repetir a instalação e o travamento do instalador com 1024 MB |
| Trocar `machine-id` e chaves SSH depois do clone | Sem isso as duas VMs teriam a mesma identidade |
| Dois compartilhamentos Samba (`producao` e `projetos`) com acesso por grupo | Atende o requisito de usuários e grupos. `augusto` acessa os dois e `pedro` só `projetos`, o que permite mostrar o acesso negado no teste |
| Apache sem TLS | Texto claro, para o `GET` aparecer legível no Wireshark |
| Site padrão do Apache desativado (`000-default`) | O único site servido é o da Cardeal, em `www.cardeal.local` |

### 2.3 Dificuldades e soluções (item 3.i)

| Problema | O que aconteceu | Solução |
| :--- | :--- | :--- |
| `srv` sem IP na Rede Interna | O IP fixo não subiu: `netplan apply` deu `Cannot find unique matching interface for enp0s3`. O `00-installer-config.yaml` herdado do clone prende a placa ao MAC da `mail` (`08:00:27:d6:b7:a4`), que não existe na `srv`. O `networkctl` mostrava a placa usando `zzzz-dracut-default.network` em vez do netplan | O `rede.sh` passou a mover também o `00-installer-config.yaml`. Depois disso a `srv` ficou com `192.168.10.10/24` e o Samba abriu a porta 445. Na `mail` não deu erro porque o MAC é o mesmo do arquivo |
| Site inacessível pelo Windows na fase A | Em NAT, só a porta 22 da `srv` estava redirecionada, e o nome `www.cardeal.local` ainda não tinha DNS | Regra de NAT `8080` para `80` para ver a página em `http://127.0.0.1:8080`. O acesso final foi pelo `cliente`, na `cardeal-lan` |
| Aviso `AH00558` no Apache | Falta um `ServerName` global | Sem efeito no funcionamento. O VirtualHost já tem o `ServerName` |

## 3. Testes feitos no PC com Windows

- Na fase A, o `setup.sh` de cada serviço passou nos próprios testes: e-mail entregue em `/home/pedro/Maildir/new` e lido por IMAP (`READ-WRITE`), `HTTP 200` no Apache, e no Samba `augusto` e `pedro` entrando e `pedro` negado em `producao` (`NT_STATUS_ACCESS_DENIED`).
- Na fase B, `ping` da `srv` para a `mail`: 3 de 3 respostas, 0% de perda. `curl` da `mail` para `http://192.168.10.10`: `HTTP 200`, com a página da Cardeal.
- Depois de reiniciar a `srv`, o IP fixo e os serviços voltaram sozinhos.
- Os testes pelo `cliente` e as capturas `wireshark/http.pcapng` e `wireshark/email.pcapng` foram feitos na montagem final e estão na seção 4 e na seção 6 do relatório.
