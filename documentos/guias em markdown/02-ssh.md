# 2. SSH — Administração remota

## 2.1. Instalar o servidor SSH

No servidor:

```bash
apt-get update
apt-get install openssh-server
systemctl enable ssh
systemctl start ssh
systemctl status ssh
```

Se o usuário `aluno` ainda não existir:

```bash
adduser aluno
```

## 2.2. Conferir a configuração

Edite:

```bash
vi /etc/ssh/sshd_config
```

Confira ou configure:

```conf
Port 22
PermitRootLogin no
PermitEmptyPasswords no
```

Reinicie:

```bash
systemctl restart ssh
```

Confira a porta:

```bash
ss -tlnp | grep :22
```

## 2.3. Testar pelo cliente

No cliente:

```bash
ssh aluno@172.16.0.1
```

Aceite a identificação do servidor, se solicitado, e informe a senha do usuário.

Para sair:

```bash
exit
```

## 2.4. Acesso por chave SSH

No cliente, como usuário `aluno`:

```bash
ssh-keygen -t ed25519
```

Aceite o caminho padrão. A passphrase é opcional.

Envie a chave pública ao servidor:

```bash
ssh-copy-id aluno@172.16.0.1
```

Informe a senha de `aluno` uma última vez e teste:

```bash
ssh aluno@172.16.0.1
```

A conexão deve utilizar a chave, sem solicitar a senha da conta.

**Atenção:** a chave privada (`id_ed25519`) fica no cliente. Somente a chave pública (`id_ed25519.pub`) deve ser copiada para o servidor.
