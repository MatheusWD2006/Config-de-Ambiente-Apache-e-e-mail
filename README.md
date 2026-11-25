# Trabalho Final — Redes de Computadores 2 (Grupo 07)

Instituto Federal Sul-Rio-Grandense, Campus Passo Fundo
Curso: Bacharelado em Ciência da Computação · Prof.: Roberto Wiest
Integrantes: Matheus Witte Ditz e Andrey DC

Infraestrutura de uma organização fictícia (domínio `g07rc2.com.br`): roteamento/NAT, DHCP, DNS, SSH, Apache (HTTP/HTTPS) e e-mail, tudo persistente após reinicialização.

> Este material **não contém** senhas, chaves privadas (`*.key`), `.htpasswd` nem arquivos de credenciais. A seção 5 explica como gerá-los.

---

## 0. Como a entrega está organizada

| Arquivo | Conteúdo |
|---|---|
| `README.md` | Este guia: plano de endereçamento e passo a passo para **reconstruir o ambiente** |
| `topologia.jpg` | Diagrama da topologia |
| `1-infra.md` | Servidor de infraestrutura: o que foi feito, problemas encontrados, conteúdo e prints dos arquivos de configuração, capturas |
| `2-email.md` | Servidor de e-mail: o que foi feito, problemas encontrados, conteúdo e prints dos arquivos de configuração, capturas |
| `3-cliente.md` | Estação cliente: o que foi feito, problemas encontrados, prints e capturas |

O **conteúdo de cada arquivo de configuração** está em `1-infra.md` e `2-email.md`. Este README traz apenas a ordem, os comandos e o que não pode faltar em cada etapa.

---

## 1. Visão geral

Diagrama da topologia: [`topologia.jpg`](topologia.jpg)

| Máquina | Hostname | Interface | IP | Serviços |
|---|---|---|---|---|
| Servidor de infraestrutura | `infra` | `enp0s3` (externa/NAT) | DHCP da VM | NAT, SSH |
| | | `enp0s8` (interna) | `172.16.0.1/16` | DHCP, DNS (BIND9), Apache, SSH |
| Servidor de e-mail | `mail` | `<PREENCHER>` | `172.16.0.2/16` | Postfix (SMTP), Dovecot (IMAP), SSH |
| Estação cliente | nome padrão (não alterado) | `<PREENCHER>` | DHCP (`172.16.1.100–172.16.1.200`) | Navegador, Thunderbird |

- **Nomes:** os servidores usam hostname curto (`infra`, `mail`). O nome completo (`infra.g07rc2.com.br`, `mail.g07rc2.com.br`) vem do `/etc/hosts` de cada máquina e dos registros do DNS. O cliente mantém o nome padrão e não tem registro no DNS.
- Rede interna: `172.16.0.0/16` (Classe B) · Gateway: `172.16.0.1` · DNS: `172.16.0.1`
- Reserva por MAC: cliente → `172.16.1.50` (MAC `<PREENCHER>`). O `host cliente` do `dhcpd.conf` é só um rótulo: o que vale é o MAC.
- Domínio de busca entregue por DHCP: `g07rc2.com.br`

---

## 2. Pré-requisitos

- Debian `<PREENCHER: versão de cada máquina>`: servidores em modo terminal (sem interface gráfica) e cliente com interface gráfica.
- VMs (`<PREENCHER: VirtualBox/outro>`):
  - **Infra**: 2 placas (Adaptador 1 = NAT, Adaptador 2 = Rede interna `<PREENCHER: nome>`).
  - **E-mail** e **Cliente**: 1 placa cada, na mesma Rede interna.
- Acesso à internet pelo NAT da VM de infra (necessário para o `apt-get`).
- Pacotes por máquina:

| Máquina | Pacotes |
|---|---|
| Infra | `net-tools iptables iptables-persistent vim rsyslog isc-dhcp-server bind9 dnsutils ssh apache2 apache2-utils openssl ssl-cert` |
| E-mail | `net-tools vim rsyslog ssh postfix dovecot-imapd` |
| Cliente | `dnsutils thunderbird wireshark curl` |

---

## 3. Onde está o conteúdo de cada arquivo de configuração

| Arquivo na máquina | Máquina | Conteúdo em |
|---|---|---|
| `/etc/hosts` | Infra | `1-infra.md` |
| `/etc/network/interfaces` | Infra | `1-infra.md` |
| `/etc/sysctl.conf` | Infra | `1-infra.md` |
| `/etc/iptables/rules.v4` | Infra | `1-infra.md` |
| `/etc/default/isc-dhcp-server` | Infra | `1-infra.md` |
| `/etc/dhcp/dhcpd.conf` | Infra | `1-infra.md` |
| `/etc/bind/named.conf.options` | Infra | `1-infra.md` |
| `/etc/bind/named.conf.local` | Infra | `1-infra.md` |
| `/etc/bind/db.g07rc2.com.br` | Infra | `1-infra.md` |
| `/etc/bind/db.172.16.rev` | Infra | `1-infra.md` |
| `/etc/ssh/sshd_config` | Infra e E-mail | `1-infra.md` e `2-email.md` |
| `/etc/apache2/sites-available/www.conf` | Infra | `1-infra.md` |
| `/etc/apache2/sites-available/intranet.conf` | Infra | `1-infra.md` |
| `/etc/hosts`, `/etc/network/interfaces`, `/etc/resolv.conf` | E-mail | `2-email.md` |
| `/etc/postfix/main.cf` e `master.cf` | E-mail | `2-email.md` |
| `/etc/dovecot/dovecot.conf` e `conf.d/*` | E-mail | `2-email.md` |

---

## 4. Como reconstruir o ambiente

Execute como root. Siga a ordem abaixo: cada etapa depende da anterior.

| # | Máquina | Itens | Precisa estar pronto antes |
|---|---|---|---|
| 1 | Infra | 4.1.1 a 4.1.3 (nome, rede, NAT) | VM com 2 placas |
| 2 | Infra | 4.1.4 e 4.1.5 (DHCP, DNS) | NAT funcionando |
| 3 | Cliente | 4.3.1 e 4.3.2 (DHCP, pacotes) | DHCP e NAT da infra |
| 4 | Infra | 4.1.6 (SSH) | Cliente com IP |
| 5 | Infra | 4.1.7 e 4.1.8 (CA, Apache) | Nomes `www` e `intranet` no DNS |
| 6 | E-mail | 4.2.1 e 4.2.2 (nome, rede, pacotes, `ssh`) | NAT e DNS da infra |
| 7 | Infra e E-mail | 4.2.3 a 4.2.5 (certificado, Postfix, Dovecot) | CA gerada (4.1.7) e `ssh` instalado no e-mail |
| 8 | Cliente | 4.3.3 e 4.3.4 (CA, Thunderbird) | Etapas 5 e 7 |

Se você mudar algo no meio do caminho, confira também:

| Se mudar... | Confira também... |
|---|---|
| IP da infra | `routers` e `domain-name-servers` do DHCP, registros A e PTR do DNS, `gateway` e `nameserver` do e-mail, comandos do cliente |
| IP do e-mail | Registro A e PTR do DNS, `ssh-copy-id` e `ssh` do cliente |
| Nome de um serviço (`www`, `intranet`, `mail`) | Zona DNS (aumentar o serial), `ServerName` do Apache, `subjectAltName` do certificado (refazer e reinstalar), conta do Thunderbird |
| Zona do DNS | Serial maior, `named-checkzone`, `service bind9 restart` |
| Nome de interface (`enp0s3`, `enp0s8`) | `interfaces`, `isc-dhcp-server`, regra NAT (`-o`) |
| CA ou certificados | Reinstalar no Apache, copiar `mail.crt` e `mail.key` para o e-mail, reimportar a CA no cliente, reiniciar Apache, Postfix e Dovecot |

### 4.1 Servidor de infraestrutura

#### 4.1.1 Preparação e nome

```bash
apt-get update
apt-get install net-tools iptables iptables-persistent vim rsyslog
echo 'export PATH=$PATH:/sbin:/bin:/usr/sbin' >> /root/.bashrc
hostnamectl set-hostname infra
```

Em `/etc/hosts`, mantenha `127.0.0.1 localhost` e substitua a linha `127.0.1.1` por `127.0.1.1   infra.g07rc2.com.br infra`.
Verificação: `hostname` (`infra`) e `hostname -f` (`infra.g07rc2.com.br`).

#### 4.1.2 Rede

Edite `/etc/network/interfaces`: `enp0s3` em DHCP e `enp0s8` com IP fixo `172.16.0.1`, máscara `255.255.0.0` (sem `gateway` na interna). Reinicie (`reboot`).
Verificação: `ip a` (enp0s3 dinâmico, enp0s8 com `172.16.0.1/16`).

#### 4.1.3 Roteamento e NAT

Em `/etc/sysctl.conf`, deixe ativa a linha `net.ipv4.ip_forward=1` e aplique:

```bash
sysctl -p
iptables -t nat -A POSTROUTING -o enp0s3 -s 172.16.0.0/16 -j MASQUERADE
iptables-save > /etc/iptables/rules.v4
```

Verificação após `reboot`: `cat /etc/iptables/rules.v4` deve conter a regra `MASQUERADE` da `172.16.0.0/16` pela `enp0s3`.
A partir daqui o e-mail e o cliente conseguem usar o `apt-get`.

#### 4.1.4 DHCP

```bash
apt-get install isc-dhcp-server
```

- `/etc/default/isc-dhcp-server`: `INTERFACESv4="enp0s8"` e `INTERFACESv6=""`.
- Faça o backup e crie o novo `dhcpd.conf`:
  ```bash
  mv /etc/dhcp/dhcpd.conf /etc/dhcp/dhcpd.conf.original
  vim /etc/dhcp/dhcpd.conf
  ```
  Deve conter: domínio e domínio de busca `g07rc2.com.br`, DNS `172.16.0.1`, sub-rede `172.16.0.0/255.255.0.0` com faixa `172.16.1.100–172.16.1.200`, `routers 172.16.0.1`, e a reserva por MAC (`172.16.1.50`).
  O MAC real vem de `ip a` no cliente (linha `link/ether`).

```bash
service isc-dhcp-server restart
systemctl enable isc-dhcp-server
```

#### 4.1.5 DNS (BIND9)

```bash
apt-get install bind9 dnsutils
cp /etc/bind/db.local /etc/bind/db.g07rc2.com.br
cp /etc/bind/db.127   /etc/bind/db.172.16.rev
```

- `named.conf.options`: encaminhador `8.8.8.8`.
- `named.conf.local`: zona direta `g07rc2.com.br` e zona reversa `16.172.in-addr.arpa`, ambas `primary`.
- `db.g07rc2.com.br`: registros `A` de `infra`, `www`, `intranet` e `mail`, `NS` e `MX 10 mail.g07rc2.com.br.`
- `db.172.16.rev`: `PTR` de `1.0` (infra) e `2.0` (mail). Como a rede é /16, o PTR usa os dois últimos octetos invertidos.

> Aumente o serial sempre que alterar uma zona. O alvo do MX deve ser um registro **A** (nunca um CNAME).

```bash
named-checkconf
named-checkzone g07rc2.com.br /etc/bind/db.g07rc2.com.br
named-checkzone 16.172.in-addr.arpa /etc/bind/db.172.16.rev
service bind9 restart
systemctl enable bind9
```

Em `/etc/resolv.conf` da infra: `search g07rc2.com.br` e `nameserver 127.0.0.1`. Depois de reiniciar, confira o arquivo: se o `dhclient` da `enp0s3` sobrescrever, reponha as duas linhas.
Se o cliente receber `REFUSED`, acrescente em `options { ... }`: `allow-recursion { 172.16.0.0/16; };`.

#### 4.1.6 SSH com chave

```bash
apt-get install ssh
```

Em `/etc/ssh/sshd_config`: `PermitRootLogin no`, `PermitEmptyPasswords no`, `PubkeyAuthentication yes` e `PasswordAuthentication no`.

```bash
sshd -t && service ssh restart
```

> Antes de ativar `PasswordAuthentication no`, copie a chave do cliente (seção 5.2) e teste a entrada sem senha. Mantenha o console da VM aberto, senão você perde o acesso.

#### 4.1.7 CA local e certificados

```bash
apt-get install openssl ssl-cert
```

Gerar conforme a seção 5.1 e instalar `web.crt`/`web.key`:

```bash
cp web.crt /etc/ssl/certs/web.crt
cp web.key /etc/ssl/private/web.key
chmod 640 /etc/ssl/private/web.key
chgrp ssl-cert /etc/ssl/private/web.key
```

Deixe a CA **pública** à disposição do cliente:

```bash
cp ~/ca/ca.crt /home/aluno/ca.crt
chown aluno:aluno /home/aluno/ca.crt
```

O `mail.crt` e o `mail.key` serão enviados ao e-mail no item 4.2.3.

#### 4.1.8 Apache

```bash
apt-get install apache2 apache2-utils
a2enmod ssl rewrite headers
mkdir -p /var/www/www /var/www/intranet
echo "<h1>Site publico g07rc2</h1>" > /var/www/www/index.html
echo "<h1>Intranet g07rc2</h1>"     > /var/www/intranet/index.html
```

Crie `/etc/apache2/sites-available/www.conf` e `intranet.conf`. Cada um tem:

- um `VirtualHost *:80` que redireciona para HTTPS;
- um `VirtualHost *:443` com `ServerName`, `DocumentRoot`, `SSLCertificateFile` e `SSLCertificateKeyFile`;
- `ErrorLog` e `CustomLog` próprios por site;
- no da intranet, autenticação Basic (`AuthUserFile /etc/apache2/.htpasswd`, `Require valid-user`).

Usuário da intranet (seção 5.3) e ativação:

```bash
a2dissite 000-default
a2ensite www intranet
apache2ctl configtest
service apache2 restart
systemctl enable apache2
```

Cada `ServerName` precisa existir no DNS e constar no `subjectAltName` do certificado. Logs separados por site em `/var/log/apache2/`.

### 4.2 Servidor de e-mail

Pré-requisitos na infra: NAT (4.1.3), DNS com `mail` e MX (4.1.5) e CA com `mail.crt` e `mail.key` (4.1.7).

#### 4.2.1 Nome e rede

```bash
hostnamectl set-hostname mail
```

- `/etc/hosts`: mantenha `127.0.0.1 localhost` e substitua a linha `127.0.1.1` por `127.0.1.1   mail.g07rc2.com.br mail`.
- `/etc/network/interfaces` (confirme o nome da interface com `ip a`): IP fixo `172.16.0.2`, máscara `255.255.0.0`, `gateway 172.16.0.1`.
- `/etc/resolv.conf`: `search g07rc2.com.br` e `nameserver 172.16.0.1`.

Reinicie. Verificação: `hostname` (`mail`), `hostname -f` (`mail.g07rc2.com.br`), `ping 172.16.0.1` e `ping 8.8.8.8`.

#### 4.2.2 Pacotes e usuário de acesso

```bash
apt-get update
apt-get install postfix dovecot-imapd rsyslog ssh
adduser aluno
```

No Postfix: "Internet Site", `g07rc2.com.br`. O `ssh` é instalado agora porque a infra envia o certificado por `scp` no próximo passo, e o usuário `aluno` recebe o arquivo e a chave do cliente (o root não entra por SSH).

#### 4.2.3 Certificado do e-mail

Gerado na CA da infra (seção 5.1). Na **infra**:

```bash
scp ~/ca/mail.crt ~/ca/mail.key aluno@172.16.0.2:/tmp/
```

No **e-mail**, como root:

```bash
mv /tmp/mail.crt /etc/ssl/certs/mail.crt
mv /tmp/mail.key /etc/ssl/private/mail.key
chmod 640 /etc/ssl/private/mail.key
chgrp ssl-cert /etc/ssl/private/mail.key
```

#### 4.2.4 Postfix e Dovecot

- **Postfix** (`/etc/postfix/main.cf` e `master.cf`): `myhostname = mail.g07rc2.com.br`, `mydomain = g07rc2.com.br`, `home_mailbox = Maildir/`, certificado `mail.crt`/`mail.key`, autenticação SASL via Dovecot e porta `587` (`submission`) com TLS obrigatório.
- **Dovecot** (`dovecot.conf` e `conf.d/10-mail.conf`, `10-auth.conf`, `10-ssl.conf`, `10-master.conf`): protocolo `imap`, `maildir:~/Maildir`, `ssl = required` com o mesmo certificado e o socket `auth` para o Postfix.

#### 4.2.5 Contas e serviços

```bash
adduser ana
adduser bia
service postfix restart
service dovecot restart
systemctl enable postfix dovecot
```

Verificação: `ss -tlnp | grep -E ':25|:587|:993'`.

#### 4.2.6 SSH

O `ssh` já foi instalado no item 4.2.2. Falta copiar a chave do cliente (seção 5.2) e, só depois de testar a entrada sem senha, ajustar o `/etc/ssh/sshd_config` como em 4.1.6.

### 4.3 Estação cliente

1. Interface cabeada em **DHCP** (sem IP manual). O cliente mantém o nome que já tem: não é preciso renomear nem registrar no DNS.
2. Instale os pacotes da seção 2.
3. Instale a CA. Busque na infra:
   ```bash
   scp aluno@172.16.0.1:ca.crt ~/
   cp ~/ca.crt /usr/local/share/ca-certificates/ca-g07rc2.crt
   update-ca-certificates
   ```
   Importe também `ca.crt` no Firefox e no Thunderbird (Configurações → Privacidade e Segurança → Certificados → Autoridades), porque eles têm repositório próprio.
4. Configure o Thunderbird: IMAP `mail.g07rc2.com.br:993` (SSL/TLS) e SMTP `mail.g07rc2.com.br:587` (STARTTLS).

---

## 5. O que NÃO está na entrega (como gerar)

**5.1 CA e certificados** (no servidor de infra, em `~/ca`)
```bash
openssl genrsa -out ca.key 4096
openssl req -x509 -new -nodes -key ca.key -sha256 -days 3650 \
  -subj "/C=BR/O=g07rc2/CN=CA Laboratorio g07rc2" -out ca.crt
```
Para cada certificado (`web` com `subjectAltName = DNS:www.g07rc2.com.br, DNS:intranet.g07rc2.com.br`; `mail` com `DNS:mail.g07rc2.com.br`): gerar chave, CSR e assinar com `openssl x509 -req ... -CA ca.crt -CAkey ca.key -extfile <arquivo.ext>`.

**5.2 Chaves SSH** (no cliente)
```bash
ssh-keygen -t ed25519
ssh-copy-id aluno@172.16.0.1
ssh-copy-id aluno@172.16.0.2     # só depois do item 4.2.2 (cria o usuário aluno no e-mail)
```
O usuário `aluno` precisa existir nos dois servidores.

**5.3 Senhas e contas**
```bash
htpasswd -c /etc/apache2/.htpasswd admin     # intranet (na infra)
adduser ana                                   # e-mail
adduser bia
```

Defina as senhas de forma privada e informe ao professor na demonstração, se necessário.