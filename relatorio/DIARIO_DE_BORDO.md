# Diário de bordo: VM `mail` (Augusto)

Registro do que foi feito, decidido e encontrado de problema na implementação da VM `mail`. Serve de material para o relatório (itens 3.b configuração das VMs, 3.h justificativas e 3.i dificuldades).

- **Data:** 22/11/2026
- **Responsável:** Augusto Menchaca
- **Estado ao fim do dia:** VM `mail` criada e com o Ubuntu Server instalado. Postfix, Dovecot e rede interna ainda não foram configurados.

## 1. O que foi feito

1. Leitura do enunciado (`docs/Trabalho Infraestrutura.pdf`) e da proposta inicial (`docs/Trabalho_Redes_Cardeal.pdf`) e revisão da estrutura do repositório.
2. Estudo do papel de cada VM e do mapa de protocolos (aplicação, transporte e rede) de cada serviço, e das respostas esperadas das quatro capturas do Wireshark.
3. Instalação do VirtualBox no Windows e download da ISO `ubuntu-26.04.1-live-server-amd64.iso` (2,73 GB).
4. Criação da VM `mail` no VirtualBox (configuração na seção 2).
5. Instalação do Ubuntu Server 26.04.1 LTS na VM, em português, com o servidor OpenSSH marcado no instalador.
6. Primeiro login como `aluno` e verificação: IP `10.0.2.15` na interface `enp0s3` (rede NAT do VirtualBox), internet funcionando.
7. Criação da regra de redirecionamento de porta do SSH no adaptador NAT: host `2223` para convidado `22`.
8. Arquivos preparados na pasta `email/` (ainda **não testados em uma VM**): `setup.sh`, `dovecot-cardeal.conf`, `rede-estatica.sh` e `PASSO_A_PASSO.md`. Só a sintaxe dos scripts foi validada (`bash -n`).

## 2. Configuração da VM `mail` (item 3.b)

| Item | Valor |
| :--- | :--- |
| Nome da VM e hostname | `mail` |
| Sistema operacional | Ubuntu Server 26.04.1 LTS (sem interface gráfica) |
| Tipo reconhecido pelo VirtualBox | Ubuntu 25.04 (Plucky Puffin) 64 bits (o VirtualBox ainda não tem a 26.04 na lista) |
| Processadores | 1 |
| Memória | 1024 MB planejada. Durante a instalação foi preciso mais (ver seção 4). Conferir o valor final em Settings, System |
| Disco | 10 GB, alocação dinâmica (`mail.vdi`) |
| Inicialização | BIOS (EFI desmarcado) |
| Instalação autônoma do VirtualBox | Desativada (instalação feita na mão) |
| Rede atual (fase A) | Adaptador 1 em NAT, IP `10.0.2.15`, interface `enp0s3` |
| Rede final (fase B) | Adaptador 1 em Rede Interna `cardeal-lan`, IP fixo `192.168.10.20/24`, gateway e DNS `192.168.10.1` |
| Usuário de administração | `aluno` |
| Uso do disco após a instalação | 56,2% de 8,02 GB na raiz `/` (o Ubuntu usou 8 GB dos 10 GB com LVM) |

## 3. Decisões e motivos (item 3.h)

| Decisão | Motivo |
| :--- | :--- |
| Ubuntu Server no lugar do Debian 12 da proposta inicial | Maior conhecimento do grupo sobre o Ubuntu. O repositório e o template do relatório já usam Ubuntu Server. Já registrado na seção 7 do template do relatório |
| Disco de 10 GB em vez dos 8 GB do README | Para dar mais folga. O Ubuntu usa o disco com LVM e a instalação ocupou mais da metade de 8 GB. Com alocação dinâmica, o espaço não é ocupado de uma vez no PC. README e template já corrigidos para 10 GB |
| Construir em duas fases (A: NAT, B: Rede Interna) | Na fase A a VM tem internet para instalar pacotes e é acessada por SSH. Na fase B ela entra na `cardeal-lan` com IP fixo, quando o `gw` do Pedro estiver pronto |
| Porta `2223` do host para a `22` da VM | A 22 do convidado é o padrão do SSH. A 2223 no host evita conflito com a porta 22 do Windows, e deixa a 2222 livre para a VM `srv` |
| Instalador em português | Sem impacto técnico; só muda o nome das opções e das mensagens |

## 4. Dificuldades encontradas e soluções (item 3.i)

| Problema | O que aconteceu | Solução |
| :--- | :--- | :--- |
| Instalador do Ubuntu 26.04 travou | Com 1024 MB de memória o instalador ficou em `connecting...` e depois mostrou `waiting for cloud-init...` e `generating crash report`, fechando a tela do instalador | Desligar a VM e aumentar a memória durante a instalação (esperado 2048 MB), esperando a tela do instalador aparecer antes de apertar teclas. A instalação concluiu depois disso |
| Setas do teclado escritas na tela (`^[[B`, `^[[A`) | Teclas apertadas enquanto o instalador ainda carregava | Esperar o instalador ficar pronto antes de navegar |
| Primeiro boot parecendo travado | Tela cheia de chaves SSH (cloud-init gerando as chaves do servidor) | Era normal. Esperar e apertar Enter para redesenhar o prompt de login |
| Dovecot 2.4 em vez do 2.3 | O Ubuntu 26.04 instala o Dovecot 2.4.2, que tem outro formato de configuração (`mail_driver` e `mail_path` no lugar de `mail_location`, blocos `passdb pam` e `userdb passwd`) | Configuração escrita para a 2.4 em `email/dovecot-cardeal.conf`, validada com `doveconf -n` |
| Domínio do Postfix gravado errado | O instalador juntou o hostname `mail` com `cardeal.local` e gravou `mailcardeal.local` em `/etc/mailname` e em `mydestination` | `email/setup.sh` regrava com `postconf -e` (`myhostname = mail.cardeal.local`, `mydomain = cardeal.local`) |
| Script sem permissão de executar | O `scp` do Windows não preserva o bit de execução: `Permission denied` ao rodar `./setup.sh` | Rodar com `sudo bash setup.sh` |
| Login IMAP funcionava, mas `select inbox` dava erro | O log do Dovecot mostrou `Failed to autocreate mailbox: Permission denied`. O Ubuntu define `mail_inbox_path = /var/mail/%{user}`, onde o usuário não tem permissão, enquanto o Postfix entrega em `~/Maildir` | `mail_inbox_path = ~/Maildir` no `dovecot-cardeal.conf`. Depois disso o IMAP retornou `1 EXISTS` |
| Teste de IMAP do `setup.sh` falhava | A resposta do servidor vinha só com `Waiting for authentication process`: logo depois do restart a autenticação do Dovecot demora alguns segundos, e o `nc -q1` fechava a conexão antes | O teste mantém a conexão aberta por 4 s e tenta até 5 vezes. A configuração do Dovecot estava correta |
| Nome da caixa de instalação autônoma | Na versão instalada do VirtualBox a caixa se chama *Proceed with Unattended Installation* (o oposto do que estava escrito antes) | Deixar a caixa desmarcada |

## 5. Pendências (próximos passos)

- [x] Memória: a VM instalada roda bem com 1024 MB (`free -h`: 956 MiB totais, 756 MiB disponíveis). O instalador é que travava com 1024 MB
- [x] Postfix e Dovecot 2.4.2 instalados e configurados (fase A). Envio local e leitura por IMAP testados com `pedro@cardeal.local`
- [ ] Tirar o snapshot `ubuntu-instalado` com a VM desligada
- [ ] Entrar por SSH pelo PowerShell: `ssh -p 2223 aluno@127.0.0.1`
- [ ] **Verificar a versão do Dovecot que o Ubuntu 26.04 instala** (`dovecot --version` depois do `apt install`). Os arquivos de `email/` foram escritos para o Dovecot 2.3. Se a versão for a 2.4, a configuração tem outro formato e o `dovecot-cardeal.conf` precisa ser adaptado
- [ ] Instalar e configurar Postfix e Dovecot (fase A), criar as contas `augusto` e `pedro` e testar o envio local
- [ ] Salvar a configuração do Postfix: `postconf -n > email/main.cf`
- [ ] Fase B: IP fixo `192.168.10.20`, Rede Interna `cardeal-lan`, teste pelo Thunderbird na VM `cliente` e captura `wireshark/email.pcapng`
- [ ] Combinar com o Pedro a mesma versão da ISO do Ubuntu e como juntar as VMs no mesmo computador (exportar e importar como `.ova`), já que a rede interna só existe entre VMs do mesmo PC

## 6. Divergências para atualizar no repositório

- ~~Disco da VM `mail` como 8 GB no `README.md` e no template~~: corrigido para 10 GB.
- Proposta inicial (PDF) cita Debian 12; a implementação usa Ubuntu Server 26.04.1 LTS. Justificativa registrada no template (seção 7).

## 7. Referências

- Mapa do trabalho (tarefas, protocolos, capturas e justificativas): https://claude.ai/artifact/T8imBV9vPwfK8PM631oS4P
- Guia passo a passo `srv` e `mail` (escrito para Debian; as diferenças para Ubuntu estão em `email/PASSO_A_PASSO.md`): https://claude.ai/artifact/53NACejBProj5ikKDR8Cpb

## 8. VM `srv` (Apache e Samba), fase A

- **Data:** 30/11/2026
- **Estado ao fim do dia:** Apache e Samba instalados, configurados e testados na `srv` ainda em NAT. A `mail` também está com Postfix e Dovecot funcionando.

### 8.1 Configuração (item 3.b)

| Item | Valor |
| :--- | :--- |
| Nome da VM e hostname | `srv` |
| Como foi criada | Clone completo do snapshot `ubuntu-instalado` da `mail`, com novos endereços MAC |
| Sistema operacional | Ubuntu Server 26.04.1 LTS (sem interface gráfica) |
| Recursos | 1 GB de RAM, disco de 10 GB (herdados da `mail`) |
| Rede atual (fase A) | Adaptador 1 em NAT, SSH pela porta `2222` do host para a `22` da VM |
| Rede final (fase B) | Rede Interna `cardeal-lan`, IP fixo `192.168.10.10/24` |
| Serviços | Apache 2.4 (HTTP, TCP 80) e Samba 4.23 (SMB, TCP 445) |

### 8.2 Decisões e motivos (item 3.h)

| Decisão | Motivo |
| :--- | :--- |
| Clonar a `mail` em vez de reinstalar o Ubuntu | A base limpa (`ubuntu-instalado`) já estava pronta. Evita repetir a instalação e o travamento do instalador com 1024 MB |
| Trocar `machine-id` e chaves SSH depois do clone | Sem isso as duas VMs teriam a mesma identidade |
| Dois compartilhamentos Samba (`producao` e `projetos`) com acesso por grupo | Atende o requisito de usuários e grupos. `augusto` acessa os dois e `pedro` só `projetos`, o que permite mostrar o acesso negado no teste |
| Apache sem TLS | Texto claro, para o `GET` aparecer legível no Wireshark |
| Site padrão do Apache desativado (`000-default`) | O único site servido é o da Cardeal, em `www.cardeal.local` |

### 8.3 Dificuldades (item 3.i)

| Problema | O que aconteceu | Solução |
| :--- | :--- | :--- |
| Site inacessível pelo Windows | Em NAT, só a porta 22 da `srv` estava redirecionada, e o nome `www.cardeal.local` ainda não tem DNS | Regra de NAT `8080` para `80` para ver a página em `http://127.0.0.1:8080`. O acesso final será pelo `cliente`, na `cardeal-lan` |
| `srv` sem IP na Rede Interna | O IP fixo não subiu: `netplan apply` deu `Cannot find unique matching interface for enp0s3`. O `00-installer-config.yaml` herdado do clone prende a placa ao MAC da `mail` (`08:00:27:d6:b7:a4`), que não existe na `srv`. O `networkctl` mostrava a placa usando `zzzz-dracut-default.network` em vez do netplan | O `rede.sh` passou a mover também o `00-installer-config.yaml`. Depois disso a `srv` ficou com `192.168.10.10/24` e o Samba abriu a porta 445. Na `mail` não deu erro porque o MAC é o mesmo do arquivo |
| `scp` com `Permission denied` | Ao copiar `email/` de novo, os arquivos que já existiam foram sobrescritos, mas os novos (`01-mail.yaml`, `rede.sh`) não foram criados, e o `main.cf` falhou por ser do `root` (gravado pelo `setup.sh` com `sudo`). A pasta copiada do Windows ficou sem permissão de escrita | Apagar a pasta na VM (`sudo rm -rf ~/email`) antes de copiar de novo |
| Aviso `AH00558` no Apache | Falta um `ServerName` global | Sem efeito no funcionamento. O VirtualHost já tem o `ServerName` |

### 8.4 Pendências

- [x] Snapshot `srv-configurada-nat` tirado antes da fase B
- [x] Reboot da `srv`: IP fixo e serviços voltam sozinhos (`192.168.10.10`, portas 80 e 445)
- [x] Fase B: IP fixo e Rede Interna `cardeal-lan` na `mail` (`192.168.10.20`) e na `srv` (`192.168.10.10`). `ping` entre as duas: 3 de 3 respostas, 0% de perda
- [ ] Testes a partir do `cliente` (HTTP, `smbclient`, Thunderbird) quando `gw` e DNS do Pedro estiverem prontos
- [ ] Capturas `wireshark/http.pcapng` e `wireshark/email.pcapng`
