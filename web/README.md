# Servidor Web (`srv`)

- **VM:** `srv` (Ubuntu Server sem GUI — 1 GB RAM / 10 GB disco)
- **Responsável:** Augusto (`@AugustoMenchaca`)
- **IP estático:** `192.168.10.10/24` (gateway e DNS `192.168.10.1`)
- **Serviço:** `Apache` (HTTP — TCP porta 80, sem TLS para inspeção no Wireshark)
- **Endereço de acesso:** `http://www.cardeal.local`

## O que colocar nesta pasta

- Configuração de rede estática da VM `srv` (se mantida aqui ou em pasta compartilhada com `samba/`).
- VirtualHost do Apache (ex.: `www.cardeal.local.conf`).
- Arquivos da página institucional da Cardeal Ltda (`index.html`, estilos/assets).
- Script de instalação e aplicação (`setup.sh`).
