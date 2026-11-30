# Servidor Web (`srv`)

- **VM:** `srv` (Ubuntu Server sem GUI — 1 GB RAM / 10 GB disco)
- **Responsável:** Augusto (`@AugustoMenchaca`)
- **IP estático:** `192.168.10.10/24` (gateway e DNS `192.168.10.1`)
- **Serviço:** `Apache` (HTTP — TCP porta 80, sem TLS para inspeção no Wireshark)
- **Endereço de acesso:** `http://www.cardeal.local`

## Arquivos

| Arquivo | Destino na VM |
| :--- | :--- |
| `www.cardeal.local.conf` | `/etc/apache2/sites-available/www.cardeal.local.conf` |
| `index.html` | `/var/www/cardeal/index.html` |
| `setup.sh` | instala o Apache, copia os arquivos, ativa o site e reinicia o serviço |

## Como aplicar

```powershell
scp -P 2222 -r web aluno@127.0.0.1:~/
```

```bash
cd ~/web && sudo bash setup.sh
```

O script termina com `HTTP 200 em www.cardeal.local`. Enquanto o DNS do `gw` não existe, o nome é testado pelo cabeçalho `Host`; depois, o acesso é por `http://www.cardeal.local` no `cliente`.
