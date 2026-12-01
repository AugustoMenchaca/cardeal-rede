# Servidor de E-mail (`mail`)

- **VM:** `mail` (Ubuntu Server sem GUI — 1 GB RAM / 10 GB disco)
- **Responsável:** Augusto (`@AugustoMenchaca`)
- **IP estático:** `192.168.10.20/24` (gateway e DNS `192.168.10.1`)
- **Serviços:** `Postfix` (SMTP — TCP porta 25) e `Dovecot` (IMAP — TCP porta 143)
- **Domínio / contas:** `usuario@cardeal.local` (servidor `mail.cardeal.local`)

## Pontos de atenção

- O `setup.sh` testa o servidor sozinho, sem DNS. O teste pelo Thunderbird no `cliente` depende do DNS da `gw` (registro `MX` de `cardeal.local` apontando para `mail.cardeal.local`).
- Manter SMTP e IMAP em texto claro (sem TLS obrigatório) para permitir leitura da troca de mensagens no Wireshark.
- Garantir o mesmo formato de caixa postal (`Maildir`) configurado tanto no Postfix (`home_mailbox = Maildir/`) quanto no Dovecot 2.4 (`mail_driver = maildir` e `mail_path = ~/Maildir`).

## Arquivos

| Arquivo | O que faz |
| :--- | :--- |
| `setup.sh` | instala o Postfix (3.10.6) e o Dovecot (2.4.2), cria as contas `augusto` e `pedro`, configura os dois serviços, testa o envio (SMTP) e a leitura (IMAP) e grava `main.cf` |
| `dovecot-cardeal.conf` | vai para `/etc/dovecot/conf.d/99-cardeal.conf` (formato do Dovecot 2.4, o instalado no Ubuntu 26.04) |
| `main.cf` | configuração final do Postfix (`postconf -n`), gerada pelo `setup.sh` |
| `01-mail.yaml` | vai para `/etc/netplan/01-mail.yaml`: IP fixo `192.168.10.20/24`. A placa é `enp0s3` no VirtualBox do Windows; no Mac ARM é `enp0s8` |
| `rede.sh` | instala o `01-mail.yaml` sem aplicar na hora (o IP novo derrubaria o SSH pela placa NAT) |
| `CREDENCIAIS.md` | usuários e senhas de teste das VMs |

## Como aplicar (da máquina Windows, com a VM em NAT)

Se a pasta já existe na VM, apagar antes (`sudo rm -rf ~/email`): copiada do Windows ela fica sem permissão de escrita e o `scp` não cria os arquivos novos.

```powershell
scp -P 2223 -r email aluno@127.0.0.1:~/
ssh -p 2223 aluno@127.0.0.1
```

```bash
cd ~/email && sudo bash setup.sh
```

O script pode ser rodado de novo sem problema.

Para a fase B (Rede Interna `cardeal-lan`):

```bash
cd ~/email && sudo bash rede.sh && sudo poweroff
```

Depois trocar o Adaptador 1 para Rede Interna `cardeal-lan` no VirtualBox e ligar a VM. Ela sobe com `192.168.10.20`.

## Como testar na mão

O `setup.sh` já faz estes testes no final, mas eles servem para repetir depois e para o relatório:

```bash
echo "teste" | mail -s "oi" pedro@cardeal.local
sudo ls /home/pedro/Maildir/new
printf 'a login pedro Pedro123\na select inbox\na logout\n' | nc 127.0.0.1 143
```

Resultado esperado no IMAP: `Logged in`, `1 EXISTS` (ou mais) e `[READ-WRITE] Select completed`.

Depois, trazer o `main.cf` gerado para o repo (PowerShell, na pasta do repo):

```powershell
scp -P 2223 aluno@127.0.0.1:~/email/main.cf email/main.cf
```
