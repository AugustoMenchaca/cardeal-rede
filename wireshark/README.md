# Capturas Wireshark

As 4 capturas foram feitas na VM `cliente`, na placa da rede interna. A análise de cada uma está no relatório.

## Arquivos

| Arquivo | Serviço / Protocolos | Como foi capturado | Perguntas respondidas no relatório |
| :--- | :--- | :--- | :--- |
| `dhcp.pcapng` | DHCP / UDP (67, 68) / IP | Iniciar captura na LAN e executar `sudo networkctl reconfigure enp0s8` (DORA: Discover, Offer, Request, Ack). | Indicar o endereço IP de origem e de destino das mensagens (destacando `0.0.0.0 -> 255.255.255.255` nas mensagens iniciais). |
| `dns.pcapng` | DNS / UDP (53) / IP | Iniciar captura e executar `dig www.cardeal.local`. | 1) Qual foi o nome da consulta?<br>2) Qual servidor respondeu a consulta (`192.168.10.1`)? |
| `http.pcapng` | HTTP / TCP (80) / IP | Iniciar captura e acessar `http://www.cardeal.local` (mostrar 3-way handshake TCP + requisição `GET`). | Qual é a URL da página que aparece na mensagem? |
| `email.pcapng` | SMTP (25) / IMAP (143) / TCP / IP | Iniciar captura e enviar e-mail pelo Thunderbird entre duas contas `@cardeal.local`. | Indicar qual parte iniciou a comunicação para a troca de mensagens *(explicar os dois níveis conforme a proposta: na camada TCP o cliente abre a conexão; na camada de aplicação SMTP o servidor envia a primeira mensagem com código `220`)*. |

## Filtros de exibição

Os arquivos foram salvos sem recorte. Para ver só os pacotes de cada serviço: `dhcp`, `dns`, `tcp.port == 80`, `tcp.port == 25` (SMTP) e `imap`.
