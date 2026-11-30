# Servidor de Arquivos SMB (`srv`)

- **VM:** `srv` (`192.168.10.10/24`)
- **Responsável:** Augusto (`@AugustoMenchaca`)
- **Serviço:** `Samba` (SMB — TCP porta 445)
- **Nome DNS:** `arquivos.cardeal.local`

## Requisitos

- Compartilhamento interno para arquivos de controle de produção e gerenciamento de projetos da Cardeal Ltda.
- Controle de acesso com usuários/grupos definidos para os funcionários.
- Validação de leitura e escrita a partir da VM `cliente` via `smbclient` (e/ou gerenciador de arquivos).

## Compartilhamentos e acesso

| Compartilhamento | Pasta na VM | Quem acessa |
| :--- | :--- | :--- |
| `producao` | `/srv/samba/producao` | grupo `producao`: `augusto` |
| `projetos` | `/srv/samba/projetos` | grupo `projetos`: `augusto` e `pedro` |

O `pedro` acessa `projetos`, mas é negado em `producao`. Senhas em [`email/CREDENCIAIS.md`](../email/CREDENCIAIS.md).

## Arquivos

| Arquivo | Destino na VM |
| :--- | :--- |
| `smb.conf` | `/etc/samba/smb.conf` |
| `setup.sh` | cria grupos, usuários, pastas e permissões, aplica o `smb.conf`, reinicia o serviço e testa |

## Como aplicar

```powershell
scp -P 2222 -r samba aluno@127.0.0.1:~/
```

```bash
cd ~/samba && sudo bash setup.sh
```

## Como testar a partir do `cliente`

```bash
smbclient -L //arquivos.cardeal.local -U augusto
smbclient //arquivos.cardeal.local/projetos -U pedro -c 'put arquivo.txt; ls; get arquivo.txt copia.txt'
```
