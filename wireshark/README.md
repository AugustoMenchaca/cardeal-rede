# Capturas Wireshark

Armazene nesta pasta os 4 arquivos de captura gerados na VM `cliente`.

## Arquivos obrigatórios

| Arquivo | Serviço / Protocolos | Como capturar | Perguntas obrigatórias a responder no relatório |
| :--- | :--- | :--- | :--- |
| `dhcp.pcapng` | DHCP / UDP (67, 68) / IP | Iniciar captura na LAN e executar `sudo dhclient -r && sudo dhclient` (DORA: Discover, Offer, Request, Ack). | Indicar o endereço IP de origem e de destino das mensagens (destacando `0.0.0.0 -> 255.255.255.255` nas mensagens iniciais). |
| `dns.pcapng` | DNS / UDP (53) / IP | Iniciar captura e executar `dig www.cardeal.local`. | 1) Qual foi o nome da consulta?<br>2) Qual servidor respondeu a consulta (`192.168.10.1`)? |
| `http.pcapng` | HTTP / TCP (80) / IP | Iniciar captura e acessar `http://www.cardeal.local` (mostrar 3-way handshake TCP + requisição `GET`). | Qual é a URL da página que aparece na mensagem? |
| `email.pcapng` | SMTP (25) / IMAP (143) / TCP / IP | Iniciar captura e enviar e-mail pelo Thunderbird entre duas contas `@cardeal.local`. | Indicar qual parte iniciou a comunicação para a troca de mensagens *(explicar os dois níveis conforme a proposta: na camada TCP o cliente abre a conexão; na camada de aplicação SMTP o servidor envia a primeira mensagem com código `220`)*. |

## Dicas para capturas limpas

- Salvar os arquivos com o filtro ou recorte adequado para evidenciar os pacotes pedidos (ou anotar no relatório os números dos frames e filtros de exibição utilizados).
- Incluir também a observação de pacotes ARP quando relevantes para a resolução de endereços MAC na LAN.
