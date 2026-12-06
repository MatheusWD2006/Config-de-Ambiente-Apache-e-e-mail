# Guia de Implantação e Configuração do Servidor de E-mail (`mail.g07rc2.com.br`)

**Disciplina:** Redes de Computadores 2  
**Grupo:** 07 — Domínio `g07rc2.com.br`  
**Serviços:** OpenSSH Server, Postfix (SMTP/Submission 587) e Dovecot (IMAPS 993)

---

## Topologia e Endereçamento de Referência

| Máquina | Papel | Interface / Rede | Endereço IP |
| :--- | :--- | :--- | :--- |
| **Host Windows** | Máquina Física | NAT (Port Forwarding `2222` $\rightarrow$ `22`) | `127.0.0.1:2222` |
| **Servidor de Infraestrutura** | DHCP, DNS (`bind9`), CA | Adaptador 1: NAT / Adaptador 2: Interna (`rc2`) | `172.16.0.1` |
| **Servidor de E-mail** | Postfix + Dovecot | Adaptador 1: Interna (`rc2`) | `172.16.0.2` |

---

## Passo 1: Preparação Inicial no Servidor de E-mail (`172.16.0.2`)

Antes de transferir arquivos via rede, garanta que o servidor de e-mail esteja com o **hostname**, o **IP estático** e o **DNS** configurados corretamente.

1. Acesse o terminal do **Servidor de E-mail** como superusuário:
   ```bash
   su -
   ```

2. Defina o nome completo do host (*FQDN*):
   ```bash
   hostnamectl set-hostname mail.g07rc2.com.br
   ```

3. Edite o arquivo `/etc/hosts` para associar o nome do servidor ao endereço local:
   ```bash
   vim /etc/hosts
   ```
   Certifique-se de que exista a linha:
   ```text
   127.0.1.1   mail.g07rc2.com.br mail
   ```
   *(Confirme com `hostname -f` — a saída deve ser exatamente `mail.g07rc2.com.br`).*

4. Verifique se `/etc/resolv.conf` aponta para o servidor DNS da infraestrutura:
   ```text
   nameserver 172.16.0.1
   ```

---

## Passo 2: Instalação e Configuração do SSH no Servidor de E-mail

Para receber o script de configuração e os certificados a partir do servidor de infraestrutura via `scp`, instale o servidor SSH e mantenha o login direto como `root` bloqueado por segurança.

1. Instale o pacote `openssh-server`:
   ```bash
   apt-get update
   apt-get install -y openssh-server
   ```

2. Edite o arquivo de configuração do daemon SSH:
   ```bash
   vim /etc/ssh/sshd_config
   ```
   Localize a diretiva `#PermitRootLogin prohibit-password`, descomente-a e defina como:
   ```text
   PermitRootLogin no
   ```

3. Reinicie o serviço SSH para aplicar a alteração:
   ```bash
   systemctl restart ssh
   systemctl enable ssh
   ```

---

## Passo 3: Instalação dos Pacotes Base (Postfix e Dovecot)

O script `configurar_mail.sh` exige que os pacotes do servidor SMTP e IMAP já estejam instalados previamente no sistema.

1. Instale o Postfix e o Dovecot IMAP:
   ```bash
   apt-get install -y postfix dovecot-imapd
   ```
   > **Nota:** Durante a instalação interativa do Postfix, selecione **Site da Internet** (*Internet Site*) e informe o domínio `g07rc2.com.br`. O script sobrescreverá todas as configurações na etapa final.

---

## Passo 4: Transferência do Script e dos Certificados

Como o servidor de e-mail está isolado na rede interna `rc2`, a transferência a partir do Windows é feita em duas etapas utilizando o servidor de infraestrutura como ponte (*jump host*) e o usuário comum (`aluno`).

### 4.1. Do Windows para o Servidor de Infraestrutura
No **Prompt de Comando (CMD) do Windows**, envie o arquivo `configurar_mail.sh` usando o redirecionamento de porta NAT (`2222`):

```cmd
scp -P 2222 "C:\caminho\para\configurar_mail.sh" aluno@127.0.0.1:/home/aluno/
```

### 4.2. Do Servidor de Infraestrutura para o Servidor de E-mail
No terminal do **Servidor de Infraestrutura (`172.16.0.1`)**, entre como `root` (`su -`) e envie tanto o script quanto os certificados gerados pela Autoridade Certificadora (`/root/ca/`):

1. **Enviar o script de configuração:**
   ```bash
   scp /home/aluno/configurar_mail.sh aluno@172.16.0.2:/home/aluno/
   ```

2. **Enviar o certificado (`mail.crt`) e a chave privada (`mail.key`) para `/tmp/`:**
   ```bash
   scp /root/ca/mail.crt /root/ca/mail.key aluno@172.16.0.2:/tmp/
   ```
   > **Importante:** O script busca automaticamente por `/tmp/mail.crt` e `/tmp/mail.key`, move-os para `/etc/ssl/certs/` e `/etc/ssl/private/` e ajusta suas permissões de segurança (`644` e `640`).

---

## Passo 5: Execução do Script de Configuração (`configurar_mail.sh`)

**Script utilizado: configurar_mail.sh**

De volta ao terminal do **Servidor de E-mail (`172.16.0.2`)**, acesse como `root` (`su -`):

1. **Remova as quebras de linha no formato Windows (`\r\n`):**
   Como o arquivo foi baixado no Windows, converta as quebras de linha para o padrão Unix antes de executar:
   ```bash
   sed -i 's/\r$//' /home/aluno/configurar_mail.sh
   ```

2. **Conceda permissão de execução e execute o script:**
   ```bash
   chmod +x /home/aluno/configurar_mail.sh
   /home/aluno/configurar_mail.sh
   ```

3. **Interação durante a execução:**
   - O script validará o certificado SSL e configurará automaticamente o Postfix (`main.cf` e `master.cf` com a porta `587` habilitada) e o Dovecot (`/etc/dovecot/conf.d/99-g07rc2.conf`).
   - Quando solicitado pelo comando `adduser`, digite e confirme a senha para as contas **`ana`** e **`bia`**, pressionando **Enter** nos campos opcionais de informações pessoais.


