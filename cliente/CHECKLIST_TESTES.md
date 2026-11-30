# Checklist de Testes e Validação

Use este roteiro na VM `cliente` após subir `gw`, `srv` e `mail`.

## 1. Rede e DHCP (`gw` — `192.168.10.1`)

- [x] Cliente recebe IP dentro da faixa `192.168.10.100`–`192.168.10.200` (`ip a`).
- [x] Gateway padrão configurado como `192.168.10.1` (`ip r`).
- [x] Servidor DNS configurado como `192.168.10.1` e domínio `cardeal.local` (`/etc/resolv.conf`).
- [x] Renovação de lease funciona (`sudo networkctl reconfigure enp0s8`, no Ubuntu 26.04 o DHCP do cliente é do systemd-networkd e não do `dhclient`) exibindo Discover, Offer, Request e Ack.
- [x] Após reboot da VM `gw`, `ip_forward`, `nftables`, `isc-dhcp-server` e `bind9` continuam ativos.

## 2. DNS (`gw` — `192.168.10.1`)

- [x] Resolução de `gw.cardeal.local` -> `192.168.10.1` (`dig gw.cardeal.local`).
- [x] Resolução de `srv.cardeal.local`, `www.cardeal.local` e `arquivos.cardeal.local` -> `192.168.10.10`.
- [x] Resolução de `mail.cardeal.local` -> `192.168.10.20`.
- [x] Consulta MX de `cardeal.local` retorna `mail.cardeal.local` (`dig cardeal.local MX`).
- [x] Resolução reversa funciona (`dig -x 192.168.10.1`, `-x 192.168.10.10`, `-x 192.168.10.20`).
- [x] Resolução de domínio externo funciona via forwarder (`dig example.com`).
- [x] Sem interferência do mDNS (`.local`) no cliente.

## 3. Acesso à Internet via Gateway/NAT (`gw`)

- [x] `ping` e navegação HTTP/HTTPS para página externa funcionam a partir do `cliente`.
- [x] Tráfego sai traduzido (NAT/masquerade) pela interface WAN do `gw`.

## 4. Servidor Web (`srv` — `192.168.10.10`)

- [x] Acesso a `http://www.cardeal.local` no navegador exibe a página da Cardeal Ltda (HTTP 200).
- [x] Tráfego ocorre em HTTP (porta 80, texto claro), permitindo inspecionar o `GET` no Wireshark.

## 5. Servidor de Arquivos SMB (`srv` — `192.168.10.10`)

- [x] Listagem de compartilhamentos funciona (`smbclient -L //arquivos.cardeal.local -U <usuario>`).
- [x] Autenticação, upload (`put`) e leitura (`get`) de arquivo no compartilhamento funcionam.

## 6. Servidor de E-mail (`mail` — `192.168.10.20`)

- [x] Duas contas `usuario@cardeal.local` configuradas no Thunderbird apontando para `mail.cardeal.local` (SMTP/25 e IMAP/143 sem criptografia).
- [x] Envio de e-mail do Usuário A para o Usuário B concluído sem erro.
- [x] Recebimento e leitura da mensagem na caixa de entrada do Usuário B via IMAP.

## 7. Capturas Wireshark

- [x] `wireshark/dhcp.pcapng` salva e validada.
- [x] `wireshark/dns.pcapng` salva e validada.
- [x] `wireshark/http.pcapng` salva e validada.
- [x] `wireshark/email.pcapng` salva e validada.
