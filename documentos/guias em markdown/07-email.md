# Guia do Serviço de E-mail (Postfix + Dovecot)

Trabalho Final de Redes de Computadores 2 — Grupo 07 · Domínio `g07rc2.com.br`

Este guia cobre **só o e-mail**: o servidor de e-mail (`mail`), o que ele precisa da infra (DNS e certificado), o SSH no servidor de e-mail e o cliente (Thunderbird). Cada passo diz **em qual máquina**, **se é comando ou arquivo** e **o que esperar**.

---

## 1. O que o trabalho pede

- Envio por **SMTP autenticado** e leitura por **IMAP com TLS** (Postfix e Dovecot).
- **Pelo menos duas contas** do domínio do grupo.
- Enviar uma mensagem de uma conta para outra **a partir do cliente** e lê-la por IMAP.
- **Relacionar a entrega ao registro MX** e apresentar os **logs da transação**.
- (Do trabalho todo) administrar os servidores por **SSH com chave**: por isso o servidor de e-mail também tem SSH.

## 2. Visão geral

| Item | Valor |
|---|---|
| Máquina | servidor de e-mail, hostname `mail` (`mail.g07rc2.com.br`) |
| IP | `172.16.0.2/16` (fixo) · gateway e DNS: `172.16.0.1` |
| SSH | porta `22`, usuário `aluno` (o root não entra por SSH) |
| SMTP | Postfix: porta `25` (entre servidores) e `587` (envio autenticado, com TLS) |
| IMAP | Dovecot: porta `993` (SSL/TLS) |
| Contas | `ana` e `bia` (usuários do Linux; endereços `ana@g07rc2.com.br` e `bia@g07rc2.com.br`) |
| Caixas | formato Maildir: `/home/<usuário>/Maildir/` |
| Certificado | `mail.crt` e `mail.key`, emitidos pela CA do grupo, nome `mail.g07rc2.com.br` |

Fluxo de uma mensagem:

```text
Thunderbird (ana)                                          Thunderbird (bia)
      |                                                            ^
      | SMTP 587 (STARTTLS + login)                                | IMAP 993 (TLS + login)
      v                                                            |
   Postfix  ---- entrega local ---->  /home/bia/Maildir/  <----  Dovecot
              (domínio g07rc2.com.br
               está em mydestination)
```

## 3. Ordem dos passos

| # | Máquina | O que faz | Seção |
|---|---|---|---|
| 1 | INFRA | Conferir DNS e certificado | 4 |
| 2 | E-MAIL | Nome, rede, `apt-get`, pacotes, usuário `aluno` | 5 |
| 3 | E-MAIL e CLIENTE | SSH com senha e cópia da chave do cliente | 6 |
| 4 | INFRA e E-MAIL | Enviar e instalar o certificado | 7 |
| 5 | E-MAIL | Postfix | 8 |
| 6 | E-MAIL | Dovecot | 9 |
| 7 | E-MAIL | Contas e serviços | 10 |
| 8 | CLIENTE | CA e Thunderbird | 11 |
| 9 | Todas | Testes | 12 e 13 |

---

## 4. Pré-requisitos na infra **[INFRA]**

A infra precisa estar pronta antes:

- NAT funcionando (o `mail` usa a infra como gateway e para o `apt-get`).
- DNS com os registros do e-mail.
- CA do grupo e o certificado do e-mail gerados.

**CONFERIR** o DNS (em qualquer VM da rede interna, por exemplo a própria infra):

```bash
dig @172.16.0.1 mail.g07rc2.com.br
dig @172.16.0.1 g07rc2.com.br MX
dig @172.16.0.1 -x 172.16.0.2
```

**Esperado:** `mail` com A `172.16.0.2`; MX `10 mail.g07rc2.com.br.`; PTR `mail.g07rc2.com.br.`

**CONFERIR** o certificado, na infra (só mostra a parte pública; **não** use `cat` na chave):

```bash
ls -l /root/ca/
openssl x509 -in /root/ca/mail.crt -noout -subject -issuer -ext subjectAltName
```

**Esperado:** aparecem `mail.crt` e `mail.key` na pasta, e o `subjectAltName` contém `DNS:mail.g07rc2.com.br`.

---

## 5. Preparação do servidor de e-mail **[E-MAIL]**

### 5.1 Nome da máquina

**COMANDO** (como root):

```bash
hostnamectl set-hostname mail
```

**ARQUIVO** `/etc/hosts` (abrir com `vi /etc/hosts`). Mantenha a linha do `localhost` e **troque a linha `127.0.1.1`**:

```text
127.0.0.1       localhost
127.0.1.1       mail.g07rc2.com.br mail
```

### 5.2 Rede (IP fixo)

Primeiro, descubra o nome da interface. **CONFERIR:**

```bash
ip a
```

**Esperado:** uma interface do tipo `enp0s3` (use o nome que aparecer).

**ARQUIVO** `/etc/network/interfaces` (abrir com `vi /etc/network/interfaces`). Deixe assim, trocando `enp0s3` se o nome for outro:

```text
auto lo
iface lo inet loopback

allow-hotplug enp0s3
iface enp0s3 inet static
address 172.16.0.2
netmask 255.255.0.0
gateway 172.16.0.1
```

**ARQUIVO** `/etc/resolv.conf` (abrir com `vi /etc/resolv.conf`):

```text
search g07rc2.com.br
nameserver 172.16.0.1
```

**COMANDO** para aplicar:

```bash
reboot
```

**CONFERIR** depois que a máquina ligar de novo (como root):

```bash
hostname
hostname -f
ip a
ping -c 2 172.16.0.1
ping -c 2 8.8.8.8
```

**Esperado:** `mail`, `mail.g07rc2.com.br`, o IP `172.16.0.2/16` na interface, e os dois `ping` respondendo (o segundo prova que o NAT da infra funciona).

### 5.3 Repositório do `apt` (Debian 11)

Se o `apt-get update` mostrar `404 Not Found`, o Debian 11 saiu do suporte. A correção está no documento de UUID, **Passo 4** (abordagem pelo VI ou por terminal). No final, o **ARQUIVO** `/etc/apt/sources.list` deve ter **uma linha ativa**:

```text
deb [check-valid-until=no] http://archive.debian.org/debian/ bullseye main
```

**CONFERIR:**

```bash
apt-get update
```

**Esperado:** termina sem erros `404`.

### 5.4 Pacotes e usuário `aluno`

**COMANDO** (como root):

```bash
echo 'export PATH=$PATH:/sbin:/bin:/usr/sbin' >> /root/.bashrc
apt-get update
apt-get install net-tools vim rsyslog dnsutils ssh postfix dovecot-imapd
adduser aluno
```

Durante a instalação do Postfix aparecem duas telas azuis:

1. **Tipo de configuração:** deixe marcado **Site da Internet** e confirme em `<Ok>` (use `Tab` para chegar ao botão).
2. **Nome do sistema de e-mail:** digite `g07rc2.com.br` (o domínio do e-mail, o que vem depois do `@`; não é o nome da máquina).

---

## 6. SSH no servidor de e-mail **[E-MAIL] e [CLIENTE]**

Nesta etapa o objetivo é permitir a conexão por senha (para a infra enviar o certificado com `scp` na seção 7) e copiar a chave SSH do cliente para o servidor de e-mail.

### 6.1 Conferir se o SSH está rodando

**CONFERIR** (como root, no e-mail):

```bash
systemctl status ssh | grep Active
ss -tlnp | grep :22
```

**Esperado:** `active (running)` e uma linha com `:22` em escuta (`sshd`).

Se não estiver ativo, **COMANDO:**

```bash
service ssh restart
systemctl enable ssh
```

### 6.2 Política de acesso

**ARQUIVO** `/etc/ssh/sshd_config` (abrir com `vi /etc/ssh/sshd_config`). Procure estas linhas (no VI: `/PermitRootLogin` e `Enter`) e deixe assim (mantenha `PasswordAuthentication` habilitado para o `scp` da seção 7):

```text
Port 22
PermitRootLogin no
PermitEmptyPasswords no
```

**COMANDO** para validar e aplicar:

```bash
sshd -t && service ssh restart
```

**Esperado:** o `sshd -t` não imprime nada (sem erro de sintaxe).

### 6.3 Testar a conexão

**COMANDO** na **[INFRA]**, como root ou `aluno`:

```bash
ssh aluno@172.16.0.2
```

Na primeira vez, responda `yes` e digite a senha do `aluno` **do e-mail**. Dentro da sessão, **CONFERIR** onde você está:

```bash
hostname
whoami
exit
```

**Esperado:** `mail` e `aluno`. O `exit` volta para a infra.

### 6.4 Copiar a chave do cliente para o e-mail **[CLIENTE]**

**COMANDO** na **[CLIENTE]**, **como `aluno`** (prompt `aluno@cliente:~$`, e **não** como root):

```bash
ssh-copy-id aluno@172.16.0.2
```

Digite a senha do `aluno` do e-mail. **Esperado:** `Number of key(s) added: 1`.

**CONFERIR** (ainda na **[CLIENTE]**, como `aluno`):

```bash
ssh aluno@172.16.0.2
```

**Esperado:** entra **sem pedir senha**. Digite `exit` para voltar.

---

## 7. Certificado do e-mail

Os certificados são gerados na CA que fica na **[INFRA]** (`/root/ca`). Quem recebe o quê:

| Máquina | Recebe | Observação |
|---|---|---|
| E-mail | `mail.crt` e `mail.key` | A chave é **privada**: fica só na infra e no e-mail |
| Cliente | `ca.crt` (público) | Para confiar nos certificados (seção 11) |

### 7.1 Enviar da infra para o e-mail

**COMANDO** na **[INFRA]**, como root:

```bash
scp /root/ca/mail.crt /root/ca/mail.key aluno@172.16.0.2:/tmp/
```

Digite a senha do `aluno` **do e-mail**. **Esperado:** duas linhas de progresso, uma por arquivo, com `100%`.

### 7.2 Instalar no e-mail

**COMANDO** na **[E-MAIL]**, como root:

```bash
mv /tmp/mail.crt /etc/ssl/certs/mail.crt
mv /tmp/mail.key /etc/ssl/private/mail.key
chmod 640 /etc/ssl/private/mail.key
chgrp ssl-cert /etc/ssl/private/mail.key
```

### 7.3 Conferir

**CONFERIR** na **[E-MAIL]**:

```bash
openssl x509 -in /etc/ssl/certs/mail.crt -noout -subject -issuer -dates -ext subjectAltName
openssl x509 -noout -modulus -in /etc/ssl/certs/mail.crt | md5sum
openssl rsa  -noout -modulus -in /etc/ssl/private/mail.key | md5sum
```

**Esperado:** o `subjectAltName` tem `DNS:mail.g07rc2.com.br`, e os **dois `md5sum` são iguais** (a chave pertence ao certificado).

---

## 8. Postfix **[E-MAIL]**

### 8.1 `main.cf`

**COMANDO** (cópia de segurança e abertura do arquivo):

```bash
cp /etc/postfix/main.cf /etc/postfix/main.cf.bkp
vi /etc/postfix/main.cf
```

**ARQUIVO** `/etc/postfix/main.cf`. Ajuste as linhas que já existirem ou acrescente as que faltarem **no final do arquivo**:

```text
myhostname = mail.g07rc2.com.br
mydomain = g07rc2.com.br
myorigin = $mydomain
mydestination = $myhostname, $mydomain, localhost
inet_interfaces = all
mynetworks = 127.0.0.0/8
home_mailbox = Maildir/

smtpd_tls_cert_file = /etc/ssl/certs/mail.crt
smtpd_tls_key_file = /etc/ssl/private/mail.key
smtpd_tls_security_level = may
smtpd_tls_auth_only = yes

smtpd_sasl_type = dovecot
smtpd_sasl_path = private/auth
smtpd_sasl_auth_enable = yes
smtpd_recipient_restrictions = permit_sasl_authenticated, reject_unauth_destination
```

O que cada grupo faz:

- `myhostname`, `mydomain`, `myorigin`, `mydestination`: dizem que este servidor é responsável por `@g07rc2.com.br` (por isso a entrega para `bia@g07rc2.com.br` é **local**).
- `mynetworks`: só o localhost confia sem login. Quem está na rede interna **precisa autenticar** para enviar.
- `home_mailbox`: cada usuário recebe em `~/Maildir/`.
- `smtpd_tls_*`: certificado do servidor; só aceita login depois de ativar o TLS.
- `smtpd_sasl_*`: o Postfix pede a autenticação ao Dovecot, pelo socket `private/auth`.
- `smtpd_recipient_restrictions`: só quem autenticou envia para fora do domínio; o resto recebe `Relay access denied`.

**Alternativa por COMANDO** (faz as mesmas alterações sem abrir o editor):

```bash
postconf -e 'myhostname = mail.g07rc2.com.br'
postconf -e 'mydomain = g07rc2.com.br'
postconf -e 'myorigin = $mydomain'
postconf -e 'mydestination = $myhostname, $mydomain, localhost'
postconf -e 'inet_interfaces = all'
postconf -e 'mynetworks = 127.0.0.0/8'
postconf -e 'home_mailbox = Maildir/'
postconf -e 'smtpd_tls_cert_file = /etc/ssl/certs/mail.crt'
postconf -e 'smtpd_tls_key_file = /etc/ssl/private/mail.key'
postconf -e 'smtpd_tls_security_level = may'
postconf -e 'smtpd_tls_auth_only = yes'
postconf -e 'smtpd_sasl_type = dovecot'
postconf -e 'smtpd_sasl_path = private/auth'
postconf -e 'smtpd_sasl_auth_enable = yes'
postconf -e 'smtpd_recipient_restrictions = permit_sasl_authenticated, reject_unauth_destination'
```

### 8.2 `master.cf` (porta 587)

**COMANDO:**

```bash
vi /etc/postfix/master.cf
```

**ARQUIVO** `/etc/postfix/master.cf`. Procure o bloco `submission` (no VI: `/submission` e `Enter`) e **tire o `#`** das quatro primeiras linhas, deixando assim. As três linhas `-o` começam com **dois espaços**:

```text
submission inet n       -       y       -       -       smtpd
  -o syslog_name=postfix/submission
  -o smtpd_tls_security_level=encrypt
  -o smtpd_sasl_auth_enable=yes
```

Na porta 587 o TLS e o login são obrigatórios.

### 8.3 Conferir a sintaxe

**CONFERIR:**

```bash
postfix check
postconf -n
```

**Esperado:** o `postfix check` **não imprime nada** (sem erro). O `postconf -n` mostra a configuração efetiva.

---

## 9. Dovecot **[E-MAIL]**

São cinco **ARQUIVOS**. Para cada um: abra com `vi <caminho>`, ajuste as linhas indicadas e salve.

**ARQUIVO** `/etc/dovecot/dovecot.conf`:

```text
protocols = imap
```

**ARQUIVO** `/etc/dovecot/conf.d/10-mail.conf`:

```text
mail_location = maildir:~/Maildir
```

**ARQUIVO** `/etc/dovecot/conf.d/10-auth.conf`:

```text
disable_plaintext_auth = yes
auth_mechanisms = plain login
```

**ARQUIVO** `/etc/dovecot/conf.d/10-ssl.conf`:

```text
ssl = required
ssl_cert = </etc/ssl/certs/mail.crt
ssl_key = </etc/ssl/private/mail.key
```

**ARQUIVO** `/etc/dovecot/conf.d/10-master.conf`. Dentro do bloco `service auth { ... }` (no VI: `/service auth` e `Enter`), **acrescente** estas linhas:

```text
  unix_listener /var/spool/postfix/private/auth {
    mode = 0660
    user = postfix
    group = postfix
  }
```

Esse socket é por onde o Postfix pergunta ao Dovecot se o login está certo.

O que cada ajuste faz: `maildir:~/Maildir` (mesmo formato do Postfix), `ssl = required` (só aceita IMAP com TLS) e `plain login` (a senha trafega, mas dentro do TLS). Os usuários são os do próprio Linux.

**CONFERIR:**

```bash
doveconf -n
```

---

## 10. Contas e serviços **[E-MAIL]**

**COMANDO** (como root):

```bash
adduser ana
adduser bia
service postfix restart
service dovecot restart
systemctl enable postfix dovecot
```

**CONFERIR:**

```bash
systemctl status postfix dovecot | grep Active
ss -tlnp | grep -E ':25|:587|:993'
getent passwd ana bia
ls -l /var/spool/postfix/private/auth
```

**Esperado:** os dois serviços `active`; portas **25**, **587** e **993** em escuta; as duas contas listadas; e o socket `auth` existindo.

---

## 11. Configurar o cliente **[CLIENTE]**

### 11.1 Confiar na CA no sistema

**COMANDO** como root no cliente (se o `ca.crt` ainda não estiver instalado por causa do HTTPS):

```bash
scp aluno@172.16.0.1:ca-g07rc2.crt ~/
cp ~/ca-g07rc2.crt /usr/local/share/ca-certificates/
update-ca-certificates
```

### 11.2 Confiar na CA no Thunderbird

O Thunderbird tem repositório de certificados próprio. Na **interface** dele: *Configurações → Privacidade e Segurança → Certificados → Gerenciar certificados → Autoridades → Importar*. Escolha o `ca-g07rc2.crt` e marque **Confiar nesta CA para identificar sites**. Sem isso, ele reclama do certificado.

### 11.3 Contas no Thunderbird

Na **interface** do Thunderbird, use **Configuração manual** (a detecção automática não encontra o servidor do laboratório). Crie as contas `ana@g07rc2.com.br` e `bia@g07rc2.com.br`:

| Campo | Entrada (IMAP) | Saída (SMTP) |
|---|---|---|
| Servidor | `mail.g07rc2.com.br` | `mail.g07rc2.com.br` |
| Porta | `993` | `587` |
| Segurança da conexão | SSL/TLS | STARTTLS |
| Autenticação | Senha normal | Senha normal |
| Nome de usuário | `ana` (sem `@domínio`) | `ana` |

---

## 12. Testes (um para cada requisito)

### Teste 1 — IMAP com TLS **[CLIENTE]**

**COMANDO** (no terminal do cliente):

```bash
openssl s_client -connect mail.g07rc2.com.br:993 -CAfile /usr/local/share/ca-certificates/ca-g07rc2.crt
```

**Esperado:** `Verify return code: 0 (ok)` e a linha `* OK ... Dovecot ready.` Digite `a1 LOGOUT` para sair.

### Teste 2 — SMTP autenticado **[CLIENTE]**

**COMANDO:**

```bash
openssl s_client -starttls smtp -connect mail.g07rc2.com.br:587 -CAfile /usr/local/share/ca-certificates/ca-g07rc2.crt -crlf
```

Depois que conectar, digite `EHLO cliente` e `Enter`. **Esperado:** a lista de recursos inclui `250-AUTH PLAIN LOGIN`. Digite `QUIT` para sair.

**Prova de que não é relay aberto** (sem login, o servidor não envia para fora). **COMANDO:**

```bash
openssl s_client -starttls smtp -connect mail.g07rc2.com.br:25 -CAfile /usr/local/share/ca-certificates/ca-g07rc2.crt -crlf
```

Depois que conectar, digite, **uma linha por vez**:

```text
EHLO cliente
MAIL FROM:<teste@g07rc2.com.br>
RCPT TO:<alguem@exemplo.com>
QUIT
```

**Esperado:** `554 5.7.1 <alguem@exemplo.com>: Relay access denied`.

### Teste 3 — Duas contas **[E-MAIL]**

**CONFERIR:**

```bash
getent passwd ana bia
```

### Teste 4 — Enviar e ler pelo cliente **[CLIENTE]** (na interface do Thunderbird)

1. Na conta `ana`, escreva para `bia@g07rc2.com.br` com assunto `Teste professor` e envie.
2. Abra a conta `bia` e mostre a mensagem na caixa de entrada.

**Se o professor pedir uma conta nova na hora**, **COMANDO** na **[E-MAIL]**:

```bash
adduser carlos
```

Envie de `ana` para `carlos@g07rc2.com.br`. Para ler, crie a conta `carlos` no Thunderbird com os dados da tabela da seção 11.3.

### Teste 5 — Persistência **[E-MAIL]**

**COMANDO:**

```bash
reboot
```

Depois que ligar de novo, **CONFERIR**:

```bash
who -b
systemctl is-enabled postfix dovecot ssh
ss -tlnp | grep -E ':25|:587|:993'
```

**Esperado:** `enabled` nos três serviços e as três portas em escuta, sem refazer nada à mão.

---

## 13. Logs e relação com o MX

**COMANDO** na **[E-MAIL]**, antes do envio (deixe rodando; `Ctrl+C` para parar):

```bash
tail -f /var/log/mail.log
```

Envie a mensagem do Teste 4 no Thunderbird. Depois, **CONFERIR** na **[E-MAIL]**:

```bash
grep "bia@g07rc2.com.br" /var/log/mail.log | tail -n 10
ls -l /home/bia/Maildir/new/
```

O que procurar no log (o texto exato varia):

| Trecho do log | O que mostra |
|---|---|
| `postfix/submission/smtpd ... sasl_username=ana` | O envio foi **autenticado** (SMTP autenticado) |
| `postfix/qmgr ... from=<ana@g07rc2.com.br>` | A mensagem entrou na fila |
| `postfix/local ... to=<bia@g07rc2.com.br> ... status=sent (delivered to maildir)` | **Entrega** na caixa da `bia` |
| `dovecot: imap-login: Login: user=<bia> ... TLS` | A leitura por **IMAP com TLS** |

**Relação com o MX.** **CONFERIR** na **[CLIENTE]**:

```bash
dig g07rc2.com.br MX
```

Explique: o registro MX diz qual servidor recebe os e-mails do domínio `g07rc2.com.br` (`mail.g07rc2.com.br`, que o DNS resolve para `172.16.0.2`). Quem envia para `alguém@g07rc2.com.br` consulta o MX para saber **para onde entregar**. No laboratório o MX aponta para o próprio servidor e, como o domínio está em `mydestination`, o Postfix faz a **entrega local** na `Maildir` (`status=sent (delivered to maildir)`).
