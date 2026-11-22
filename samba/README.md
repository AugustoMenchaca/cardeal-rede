# Servidor de Arquivos SMB (`srv`)

- **VM:** `srv` (`192.168.10.10/24`)
- **Responsável:** Augusto (`@AugustoMenchaca`)
- **Serviço:** `Samba` (SMB — TCP porta 445)
- **Nome DNS:** `arquivos.cardeal.local`

## Requisitos

- Compartilhamento interno para arquivos de controle de produção e gerenciamento de projetos da Cardeal Ltda.
- Controle de acesso com usuários/grupos definidos para os funcionários.
- Validação de leitura e escrita a partir da VM `cliente` via `smbclient` (e/ou gerenciador de arquivos).

## O que colocar nesta pasta

- `smb.conf` (`/etc/samba/smb.conf`)
- Script de criação dos diretórios compartilhados, permissões, usuários Samba e aplicação do serviço (`setup.sh`).
