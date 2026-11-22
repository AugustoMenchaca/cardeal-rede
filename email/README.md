# Servidor de E-mail (`mail`)

- **VM:** `mail` (Ubuntu Server sem GUI — 1 GB RAM / 8 GB disco)
- **Responsável:** Augusto (`@AugustoMenchaca`)
- **IP estático:** `192.168.10.20/24` (gateway e DNS `192.168.10.1`)
- **Serviços:** `Postfix` (SMTP — TCP porta 25) e `Dovecot` (IMAP — TCP porta 143)
- **Domínio / contas:** `usuario@cardeal.local` (servidor `mail.cardeal.local`)

## Pontos de atenção

- Instalar e testar somente após o DNS estar respondendo o registro `MX` de `cardeal.local` apontando para `mail.cardeal.local`.
- Manter SMTP e IMAP em texto claro (sem TLS obrigatório) para permitir leitura da troca de mensagens no Wireshark.
- Garantir o mesmo formato de caixa postal (`Maildir`) configurado tanto no Postfix (`home_mailbox = Maildir/`) quanto no Dovecot (`mail_location = maildir:~/Maildir`).
- Criar ao menos duas contas de usuários (ex.: `augusto@cardeal.local` e `pedro@cardeal.local`) para demonstração da troca interna pelo Thunderbird.

## O que colocar nesta pasta

- Configuração de rede estática da VM `mail`.
- Arquivos do Postfix (ex.: `main.cf`).
- Arquivos do Dovecot (ex.: `dovecot.conf`, `10-mail.conf`, `10-auth.conf`, `10-master.conf`).
- Script de criação dos usuários e aplicação dos serviços (`setup.sh`).
