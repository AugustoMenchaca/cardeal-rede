# Servidor de E-mail (`mail`)

- **VM:** `mail` (Ubuntu Server sem GUI — 1 GB RAM / 10 GB disco)
- **Responsável:** Augusto (`@AugustoMenchaca`)
- **IP estático:** `192.168.10.20/24` (gateway e DNS `192.168.10.1`)
- **Serviços:** `Postfix` (SMTP — TCP porta 25) e `Dovecot` (IMAP — TCP porta 143)
- **Domínio / contas:** `usuario@cardeal.local` (servidor `mail.cardeal.local`)

## Pontos de atenção

- Instalar e testar somente após o DNS estar respondendo o registro `MX` de `cardeal.local` apontando para `mail.cardeal.local`.
- Manter SMTP e IMAP em texto claro (sem TLS obrigatório) para permitir leitura da troca de mensagens no Wireshark.
- Garantir o mesmo formato de caixa postal (`Maildir`) configurado tanto no Postfix (`home_mailbox = Maildir/`) quanto no Dovecot 2.4 (`mail_driver = maildir` e `mail_path = ~/Maildir`).
- Criar ao menos duas contas de usuários (ex.: `augusto@cardeal.local` e `pedro@cardeal.local`) para demonstração da troca interna pelo Thunderbird.

## Arquivos

| Arquivo | O que faz |
| :--- | :--- |
| `setup.sh` | ajusta o Postfix com `postconf -e`, instala o arquivo do Dovecot, valida e reinicia os serviços |
| `dovecot-cardeal.conf` | vai para `/etc/dovecot/conf.d/99-cardeal.conf` (Dovecot **2.4.2**, o instalado no Ubuntu 26.04) |
| `CREDENCIAIS.md` | usuários e senhas de teste das contas |

Pacotes já instalados: `postfix` 3.10.6 e `dovecot-imapd` 2.4.2. As contas `augusto` e `pedro` já existem (`adduser`).

## Como aplicar (da máquina Windows, com a VM em NAT)

```powershell
scp -P 2223 -r email aluno@127.0.0.1:~/
ssh -p 2223 aluno@127.0.0.1
```

```bash
cd ~/email && sudo bash setup.sh
```

O script instala os pacotes, cria as contas `augusto` e `pedro`, configura Postfix e Dovecot, **testa o envio (SMTP) e a leitura (IMAP)** e grava `main.cf` na própria pasta. Pode ser rodado de novo sem problema.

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
