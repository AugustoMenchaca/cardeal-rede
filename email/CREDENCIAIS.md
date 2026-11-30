# Credenciais do laboratório

Senhas de teste das VMs do trabalho (ambiente isolado, sem acesso externo). Repositório privado.

| VM | Usuário | Senha | Uso |
| :--- | :--- | :--- | :--- |
| `mail` | `aluno` | `Aluno123` | administração (sudo) e SSH |
| `mail` | `augusto` | `Augusto123` | conta de e-mail `augusto@cardeal.local` |
| `mail` | `pedro` | `Pedro123` | conta de e-mail `pedro@cardeal.local` |
| `srv` | `aluno` | `Aluno123` | administração (sudo) e SSH |
| `srv` | `augusto` | `Augusto123` | usuário Samba (grupos `producao` e `projetos`) |
| `srv` | `pedro` | `Pedro123` | usuário Samba (grupo `projetos`) |

SSH na fase A (placa em NAT):
- `mail`: `ssh -p 2223 aluno@127.0.0.1`
- `srv`: `ssh -p 2222 aluno@127.0.0.1`
