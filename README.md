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
