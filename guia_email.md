# Guia do Serviço de E-mail (Postfix + Dovecot)

Trabalho Final de Redes de Computadores 2 — Grupo 07 · Domínio `g07rc2.com.br`

Este guia cobre **só o e-mail**: o servidor de e-mail (`mail`), o que ele precisa da infra (DNS e certificado), o SSH no servidor de e-mail e o cliente (Thunderbird). Cada passo diz **em qual máquina**, **se é comando ou arquivo** e **o que esperar**.

---

## 0. Como ler este guia

### 0.1 Legenda

| Marcação | Significa | Como fazer |
|---|---|---|
| **[INFRA]**, **[E-MAIL]**, **[CLIENTE]** | Em qual máquina o passo é feito | Abra o terminal daquela máquina e **confira o nome no prompt** antes de digitar (tabela 0.2) |
| **COMANDO** | Algo que você **digita no terminal** e confirma com `Enter` | Está sempre em um bloco `bash`. Linhas que começam com `#` são comentários: não digite |
| **ARQUIVO** | O **conteúdo que deve ficar dentro de um arquivo** | O caminho vem em destaque. Abra o arquivo com `vi`, ajuste, salve. **Não digite o conteúdo no terminal**. Está sempre em um bloco `text` |
| **CONFERIR** | Um comando **só para ver o resultado**, sem alterar nada | Compare com o que está em **Esperado** |
| **PRINT** | Evidência para o documento com os prints | Tire o print da tela indicada |

Regra rápida: bloco `bash` = **digitar no terminal**; bloco `text` = **conteúdo de um arquivo**.

### 0.2 Em qual máquina estou?

| Máquina | Prompt no terminal | Como virar root |
|---|---|---|
| Infra | `root@infra:~#` | Se aparecer `aluno@infra:~$`, digite `su -` e a senha do root |
| E-mail | `root@mail:~#` | Se aparecer `aluno@mail:~$`, digite `su -` e a senha do root |
| Cliente | `root@cliente:~#` ou `aluno@cliente:~$` | Cada passo diz se é como root (`#`) ou como `aluno` (`$`) |

O prompt termina em `#` quando é **root** e em `$` quando é **usuário comum**.

### 0.3 Mini-guia do VI (para os passos de ARQUIVO)

1. Abra o arquivo: `vi /caminho/do/arquivo` (é um COMANDO).
2. O VI abre em **modo normal** (as teclas são comandos, não digitam). Aperte **`i`** para escrever: aparece `-- INSERÇÃO --` embaixo.
3. Edite o texto. Para sair do modo de inserção, aperte **`Esc`**.
4. Para **salvar e sair**: `Esc`, digite **`:wq`** e `Enter`. Para sair **sem salvar**: `Esc`, `:q!` e `Enter`.
5. Para **procurar** uma palavra: no modo normal, digite `/palavra` e `Enter`. Para **desfazer**: `Esc` e `u`.
6. Para apagar o `#` do começo de uma linha: no modo normal, `Home` e depois `x`.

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
| 3 | E-MAIL | SSH com senha (necessário para receber o certificado) | 6 |
| 4 | INFRA e E-MAIL | Enviar e instalar o certificado | 7 |
| 5 | E-MAIL | Postfix | 8 |
| 6 | E-MAIL | Dovecot | 9 |
| 7 | E-MAIL | Contas e serviços | 10 |
| 8 | CLIENTE | CA e Thunderbird | 11 |
| 9 | Todas | Testes | 12 e 13 |
| 10 | CLIENTE e E-MAIL | SSH por chave (**por último**) | 14 |

> O SSH por chave fica por último de propósito: ao desligar a senha, o `scp` do certificado (seção 7) deixa de funcionar.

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

> **Se o disco do e-mail veio de uma cópia da infra:** o sistema pode ter serviços da infra ligados (DHCP, DNS, Apache). O **DHCP** deles na mesma rede brigaria com o da infra. **CONFERIR:**
>
> ```bash
> systemctl list-unit-files --state=enabled | grep -E "dhcp|bind|apache"
> ```
>
> Se aparecer algum, **COMANDO** para desligar: `systemctl disable --now isc-dhcp-server bind9 apache2` (use só os nomes que apareceram).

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

> O `127.0.1.1` é um endereço local (só vale dentro da própria máquina). **Não** é o IP de rede do e-mail.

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

**PRINT:** `/etc/hosts`, `/etc/network/interfaces`, `/etc/resolv.conf` e a saída dos comandos de conferência.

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

> Se a infra ainda não existir, use a placa do e-mail em **NAT temporariamente** só para instalar os pacotes, e depois volte para **Rede interna**.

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

> Se o `adduser aluno` disser que o usuário **já existe**, está tudo bem: só confirme que você sabe a senha dele. Se não souber, defina outra com `passwd aluno`.

---

## 6. SSH no servidor de e-mail, parte 1: acesso por senha **[E-MAIL]**

Nesta etapa o objetivo é só **permitir a conexão por senha**, porque a infra precisa dela para enviar o certificado com `scp` (seção 7). O SSH por chave é a parte 2 (seção 14).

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

**ARQUIVO** `/etc/ssh/sshd_config` (abrir com `vi /etc/ssh/sshd_config`). Procure estas linhas (no VI: `/PermitRootLogin` e `Enter`) e deixe assim. **Não mexa em `PasswordAuthentication` agora**:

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

> Se aparecer `Connection refused`: o serviço `ssh` está parado ou não instalado no e-mail. Se aparecer `Connection timed out`: confira o IP, a rede interna das VMs e o `ping 172.16.0.2`. Se aparecer `Permission denied`: usuário ou senha errados.

**PRINT:** o `ssh aluno@172.16.0.2` com `hostname` mostrando `mail`.

---

## 7. Certificado do e-mail

Os certificados são gerados na CA que fica na **[INFRA]** (`/root/ca`). Quem recebe o quê:

| Máquina | Recebe | Observação |
|---|---|---|
| E-mail | `mail.crt` e `mail.key` | A chave é **privada**: fica só na infra e no e-mail |
| Cliente | `ca.crt` (público) | Para confiar nos certificados (seção 11) |
## 78. **até aqui**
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

> A chave `mail.key` **não** vai para a entrega nem para o repositório. Não faça `cat` dela e não tire print dela.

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

**PRINT:** `postconf -n` e o bloco `submission` (`grep -A3 "^submission" /etc/postfix/master.cf`).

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

> O `<` antes do caminho é obrigatório: significa "ler o conteúdo do arquivo".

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

**PRINT:** `doveconf -n` (ou um print de cada arquivo alterado).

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

> A pasta `Maildir` de cada conta é criada sozinha na primeira entrega (ou no primeiro login IMAP).

**PRINT:** `ss -tlnp`, `getent passwd ana bia` e `systemctl status`.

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

> O usuário é o nome do Linux (`ana`), e **não** o e-mail completo.

**PRINT:** as telas de configuração do servidor de entrada e de saída das duas contas.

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

**PRINT:** a mensagem sendo enviada (com `ana` como remetente) e a mensagem recebida na conta `bia`.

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

**PRINT:** o `dig` do MX, o trecho do `mail.log` da transação e o `ls -l /home/bia/Maildir/new/`.

---

## 14. SSH no servidor de e-mail, parte 2: chave **[CLIENTE] e [E-MAIL]**

> **Faça esta parte por último**, depois que o certificado já foi enviado (seção 7). Ao desligar a senha, a infra não consegue mais enviar arquivos para o e-mail por `scp` com senha.

### 14.1 Copiar a chave do cliente para o e-mail

**COMANDO** na **[CLIENTE]**, **como `aluno`** (prompt `aluno@cliente:~$`, e **não** como root):

```bash
ssh-copy-id aluno@172.16.0.2
```

Digite a senha do `aluno` do e-mail. **Esperado:** `Number of key(s) added: 1`.

> Se aparecer `No identities found`, a chave ainda não existe no cliente. **COMANDO** `ssh-keygen -t ed25519` (aceite os padrões com `Enter`) e repita o `ssh-copy-id`.

**CONFERIR** (ainda na **[CLIENTE]**, como `aluno`):

```bash
ssh aluno@172.16.0.2
```

**Esperado:** entra **sem pedir senha**. Digite `exit` para voltar.

### 14.2 Desligar a senha no e-mail

**ARQUIVO** `/etc/ssh/sshd_config` na **[E-MAIL]** (abrir como root com `vi /etc/ssh/sshd_config`). Deixe estas linhas assim (se alguma estiver comentada com `#`, tire o `#`):

```text
PermitRootLogin no
PermitEmptyPasswords no
PubkeyAuthentication yes
PasswordAuthentication no
```

**COMANDO** na **[E-MAIL]**, como root:

```bash
sshd -t && service ssh restart
```

> **Mantenha uma sessão SSH já aberta** (ou o console da VM) enquanto reinicia. Se algo estiver errado, ainda dá para corrigir. Sem isso você pode ficar sem acesso.

### 14.3 Testar

**CONFERIR** na **[CLIENTE]**, como `aluno`:

```bash
ssh aluno@172.16.0.2
ssh -v aluno@172.16.0.2 2>&1 | grep -E "Offering public key|Authenticated"
ssh -o PubkeyAuthentication=no aluno@172.16.0.2
```

**Esperado:** o primeiro entra **sem senha**; o segundo mostra `Authenticated ... using "publickey"`; o terceiro **falha** com `Permission denied (publickey)`. Isso prova que o acesso é só por chave.

**PRINT:** o `ssh` entrando sem senha (com `hostname` mostrando `mail`) e o `Permission denied (publickey)`.

> Se precisar enviar outro arquivo da infra para o e-mail depois disso, ligue a senha de novo (`PasswordAuthentication yes` + `service ssh restart`) ou copie a chave da infra com `ssh-copy-id`.

---

## 15. Problemas comuns

| Sintoma | Causa provável | O que fazer |
|---|---|---|
| `apt-get` com `404 Not Found` | Debian 11 sem suporte | `sources.list` apontando para o `archive.debian.org` (seção 5.3) |
| `ssh`: `Connection refused` | Serviço SSH parado ou não instalado no e-mail | `systemctl status ssh` e `service ssh restart` (seção 6.1) |
| `ssh`: `Connection timed out` | IP ou rede interna errados | `ping 172.16.0.2`; confira a Rede interna das VMs |
| `ssh`: `Permission denied` | Usuário/senha errados, ou senha desligada sem a chave copiada | Usar `aluno`; conferir a seção 14 |
| `scp` falha depois de desligar a senha | `PasswordAuthentication no` | Ver a nota no fim da seção 14 |
| Thunderbird reclama do certificado | CA não importada no Thunderbird | Importar o `ca.crt` (seção 11.2) |
| `Relay access denied` ao enviar | Envio sem login ou na porta errada | Usar porta `587`, STARTTLS e `Senha normal` |
| Falha de autenticação | Usuário digitado como e-mail completo, ou senha errada | Usar `ana` (sem `@domínio`); testar com `doveadm auth test ana` |
| `warning: SASL: Connect to private/auth failed` no log | Socket do Dovecot ausente | Conferir o `unix_listener` em `10-master.conf`, reiniciar o Dovecot e ver `ls -l /var/spool/postfix/private/auth` |
| Chave ou certificado não lidos | Permissão ou caminho errado | `chmod 640` e `chgrp ssl-cert` na chave; conferir os caminhos em `main.cf` e `10-ssl.conf` |
| IMAP/SMTP não conectam | Serviço parado ou porta fechada | `systemctl status postfix dovecot` e `ss -tlnp` |
| Mensagem não chega | Erro na entrega local | `tail -n 30 /var/log/mail.log` e `postqueue -p` (fila) |
| `mail` resolve para o IP errado | Registro A incorreto na zona | Corrigir na infra (`mail IN A 172.16.0.2`), aumentar o serial e reiniciar o `bind9` |
| Erro de sintaxe ao reiniciar | Erro de digitação nos arquivos | `postfix check`, `doveconf -n` e `journalctl -u dovecot -n 30` |

> Cada problema que vocês de fato tiverem vale um item no relatório técnico: **problema**, **causa** e **correção**.

---

## 16. Checklist

- [ ] Hostname `mail`, `hostname -f` = `mail.g07rc2.com.br`
- [ ] IP `172.16.0.2/16`, gateway e DNS `172.16.0.1`
- [ ] `apt-get` funcionando e pacotes instalados
- [ ] SSH com senha funcionando (parte 1)
- [ ] `mail.crt` e `mail.key` instalados, `openssl` conferido
- [ ] `main.cf` e `master.cf` (porta 587) configurados, `postfix check` sem erros
- [ ] Dovecot configurado (`doveconf -n`)
- [ ] Contas `ana` e `bia` criadas
- [ ] Portas 25, 587 e 993 em escuta
- [ ] CA importada no cliente e no Thunderbird
- [ ] Contas configuradas no Thunderbird
- [ ] Testes 1 a 5 feitos, com PRINT
- [ ] Log da transação e `dig` do MX com PRINT
- [ ] SSH por chave (parte 2) feito por último, com PRINT

### Prints para o documento

1. `/etc/hosts`, `/etc/network/interfaces`, `/etc/resolv.conf`, `hostname -f`
2. `/etc/apt/sources.list` (se precisou corrigir)
3. SSH com senha para o e-mail (`hostname` mostrando `mail`)
4. `postconf -n` e o bloco `submission` do `master.cf`
5. `doveconf -n`
6. `ss -tlnp`, `getent passwd ana bia`, `systemctl status postfix dovecot`
7. Telas do Thunderbird (servidores de entrada e de saída)
8. Mensagem enviada por `ana` e recebida por `bia`
9. `tail`/`grep` do `/var/log/mail.log` e `ls -l /home/bia/Maildir/new/`
10. `dig g07rc2.com.br MX`
11. `openssl s_client` (993 e 587) e o `Relay access denied`
12. Persistência: `who -b`, `systemctl is-enabled`, `ss -tlnp`
13. SSH por chave: entrada sem senha e `Permission denied (publickey)`
