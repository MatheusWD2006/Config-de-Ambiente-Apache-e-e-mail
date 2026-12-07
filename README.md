# Trabalho Final — Redes de Computadores II
# Alunos: Andrey DC Silva e Matheus Witte Ditz

**Domínio:** `g07rc2.com.br`
**Sistema:** Debian
**Ambiente:** VirtualBox

## 1. Estrutura do projeto
O projeto utiliza três máquinas virtuais:

- **Servidor de infraestrutura:** responsável por NAT, DHCP, DNS, SSH e Apache
- **Servidor de e-mail:** responsável por SMTP e IMAP
- **Cliente:** utiliza os serviços disponibilizados pelos servidores

## 2. Plano de endereçamento
Rede interna: `172.16.0.0/16`
Máscara: `255.255.0.0`

| Máquina         | Interface | Endereço IP |
| --------------- | --------- | ----------- |
| Infra (externa) | enp0s3    | DHCP        |
| Infra (interna) | enp0s8    | 172.16.0.1  |
| E-mail          | Interna   | 172.16.0.2  |
| Cliente         | Interna   | DHCP        |

**Configurações da rede:**
- Gateway: `172.16.0.1`
- DNS: `172.16.0.1`
- Broadcast: `172.16.255.255`
- Faixa DHCP: `172.16.0.100–172.16.0.200`
- IP reservado do cliente: `172.16.0.50`

## 3. Configuração das VMs
- **Infra:** Adaptador 1 em NAT e Adaptador 2 em rede interna (`redeint`)
- **E-mail:** uma interface na rede interna
- **Cliente:** uma interface na rede interna

## 4. Servidor de infraestrutura
| Serviço | Função                           |
| ------- | -------------------------------- |
| NAT     | Compartilhar o acesso à Internet |
| DHCP    | Distribuir IPs automaticamente   |
| DNS     | Resolver nomes e endereços IP    |
| SSH     | Administração remota por chave   |
| Apache  | Hospedagem de páginas Web        |
| HTTPS   | Acesso seguro às páginas         |
| CA      | Autoridade certificadora local   |

### DNS
- Domínio: `g07rc2.com.br`
- `infra.g07rc2.com.br` → `172.16.0.1`
- `mail.g07rc2.com.br` → `172.16.0.2`
- Registro MX → `mail.g07rc2.com.br`
- Zona reversa: `16.172.in-addr.arpa`

### DHCP
Deve fornecer:
- Endereço IP
- Máscara de rede
- Gateway
- DNS
- Domínio de pesquisa
- Reserva de IP por MAC

## 5. Servidor de e-mail
Endereço IP: `172.16.0.2`

| Serviço | Software | Função              |
| ------- | -------- | ------------------- |
| SMTP    | Postfix  | Envio de e-mails    |
| IMAP    | Dovecot  | Acesso às mensagens |

Domínio de e-mail: `g07rc2.com.br`.

## 6. Cliente
Deve possuir:
- Navegador Web
- Cliente de e-mail
- Cliente SSH
- Configuração automática via DHCP

## 7. Ordem de configuração
1. Preparar o servidor de infraestrutura
2. Configurar interfaces de rede
3. Configurar roteamento e NAT
4. Configurar DHCP
5. Configurar DNS
6. Configurar SSH
7. Configurar CA
8. Configurar Apache e HTTPS
9. Preparar o servidor de e-mail
10. Instalar e configurar Postfix e Dovecot
11. Configurar o cliente
12. Instalar a CA no cliente

## 8. Endereçamento dos arquivos do projeto

| Arquivo | Caminho | Descrição |
| --- | --- | --- |
| [README.md](README.md) | `README.md` | Visão geral, plano de endereçamento e índice de arquivos |
| [trabalho 2 redes 2.pdf](trabalho%202%20redes%202.pdf) | `trabalho 2 redes 2.pdf` | Especificação do Trabalho Final de Redes II |
| [Prints Trabalho II - RCII .pdf](Prints%20Trabalho%20II%20-%20RCII%20.pdf) | `Prints Trabalho II - RCII .pdf` | Capturas de tela (prints) do trabalho |
| [topologia.jpg](topologia.jpg) | `topologia.jpg` | Diagrama da topologia da rede |
| [comandos_de_teste_do_servi_o_de_e_mail.txt](comandos_de_teste_do_servi_o_de_e_mail.txt) | `comandos_de_teste_do_servi_o_de_e_mail.txt` | Comandos de teste e verificação do serviço de e-mail |
| [Plano.md](documentos/Plano.md) | `documentos/Plano.md` | Plano inicial de estrutura e configuração |
| [Problemas encontrados.md](documentos/Problemas%20encontrados.md) | `documentos/Problemas encontrados.md` | Resolução de conflito de UUID no VirtualBox e correção do `apt-get` |
| [Link Prints Trabalho II - RCII](documentos/Link%20Prints%20Trabalho%20II%20-%20RCII) | `documentos/Link Prints Trabalho II - RCII` | Link para o documento online com os prints do trabalho |
| [Capturas de Pacotes.pdf](documentos/Capturas%20de%20pacotes/Capturas%20de%20Pacotes.pdf) | `documentos/Capturas de pacotes/Capturas de Pacotes.pdf` | Análise das capturas de pacotes |
| [dhcp.pcap](documentos/Capturas%20de%20pacotes/dhcp.pcap) | `documentos/Capturas de pacotes/dhcp.pcap` | Captura de pacotes DHCP |
| [tls.pcap](documentos/Capturas%20de%20pacotes/tls.pcap) | `documentos/Capturas de pacotes/tls.pcap` | Captura de pacotes TLS |
| [cliente email.pdf](documentos/Cliente/cliente%20email.pdf) | `documentos/Cliente/cliente email.pdf` | Documentação do cliente de e-mail |
| [Configuracoes_Cliente.pdf](documentos/Cliente/Configuracoes_Cliente.pdf) | `documentos/Cliente/Configuracoes_Cliente.pdf` | Configurações e testes da máquina cliente |
| [Configs e Testes da infra.pdf](documentos/Server%20Infra/Configs%20e%20Testes%20da%20infra.pdf) | `documentos/Server Infra/Configs e Testes da infra.pdf` | Configurações e testes do servidor de infraestrutura |
| [Configs e testes do mail.pdf](documentos/Server%20mail/Configs%20e%20testes%20do%20mail.pdf) | `documentos/Server mail/Configs e testes do mail.pdf` | Configurações e testes do servidor de e-mail |
| [analise dos logs.md](documentos/Server%20mail/analise%20dos%20logs.md) | `documentos/Server mail/analise dos logs.md` | Análise dos logs do servidor de e-mail |
| [logs_email.txt](documentos/Server%20mail/logs_email.txt) | `documentos/Server mail/logs_email.txt` | Logs extraídos de `/var/log/mail.log` |
| [problemas com o thunderbird e resolução.md](documentos/Server%20mail/problemas%20com%20o%20thunderbird%20e%20resolu%C3%A7%C3%A3o.md) | `documentos/Server mail/problemas com o thunderbird e resolução.md` | Instalação/configuração do Thunderbird e resolução de problemas |
| [script para configuração do mail.md](documentos/Server%20mail/script%20para%20configura%C3%A7%C3%A3o%20do%20mail.md) | `documentos/Server mail/script para configuração do mail.md` | Guia de implantação do servidor de e-mail |
| [configurar_mail.sh](documentos/Server%20mail/configurar_mail.sh) | `documentos/Server mail/configurar_mail.sh` | Script Bash de configuração do Postfix e Dovecot |
| [senhas ana e bia.txt](documentos/Server%20mail/senhas%20ana%20e%20bia.txt) | `documentos/Server mail/senhas ana e bia.txt` | Senhas das contas de e-mail `ana` e `bia` |
| [01-rede-dhcp-nat.md](documentos/guias%20em%20markdown/01-rede-dhcp-nat.md) | `documentos/guias em markdown/01-rede-dhcp-nat.md` | Guia 1: Rede, DHCP e NAT |
| [02-ssh.md](documentos/guias%20em%20markdown/02-ssh.md) | `documentos/guias em markdown/02-ssh.md` | Guia 2: Administração remota com SSH |
| [03-dns-bind9.md](documentos/guias%20em%20markdown/03-dns-bind9.md) | `documentos/guias em markdown/03-dns-bind9.md` | Guia 3: DNS com BIND9 |
| [04-certificados-openssl.md](documentos/guias%20em%20markdown/04-certificados-openssl.md) | `documentos/guias em markdown/04-certificados-openssl.md` | Guia 4: Certificados digitais com OpenSSL |
| [05-apache2.md](documentos/guias%20em%20markdown/05-apache2.md) | `documentos/guias em markdown/05-apache2.md` | Guia 5: Servidor Web Apache2 e HTTPS |
| [06-cliente-testes-e-reinicio.md](documentos/guias%20em%20markdown/06-cliente-testes-e-reinicio.md) | `documentos/guias em markdown/06-cliente-testes-e-reinicio.md` | Guia 6: Cliente, testes e reinicialização |
| [07-email.md](documentos/guias%20em%20markdown/07-email.md) | `documentos/guias em markdown/07-email.md` | Guia 7: Serviço de e-mail (Postfix + Dovecot) |
| [email limpo.md](documentos/guias%20em%20markdown/email%20limpo.md) | `documentos/guias em markdown/email limpo.md` | Guia do serviço de e-mail simplificado (sem notas, checklist e problemas comuns) |
