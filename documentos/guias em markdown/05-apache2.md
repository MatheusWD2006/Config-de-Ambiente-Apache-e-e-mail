# 5. Servidor Web — Apache2

## 5.1. Instalar e habilitar módulos

No servidor:

```bash
apt-get update
apt-get install apache2 apache2-utils
a2enmod ssl rewrite headers
```

## 5.2. Criar os diretórios e páginas

```bash
mkdir -p /var/www/www /var/www/intranet
echo "<h1>Site publico g07rc2</h1>" > /var/www/www/index.html
echo "<h1>Intranet g07rc2</h1>" > /var/www/intranet/index.html
```

## 5.3. Configurar o site público

Crie:

```bash
vi /etc/apache2/sites-available/www.conf
```

Conteúdo:

```apache
<VirtualHost *:80>
    ServerName www.g07rc2.com.br
    Redirect permanent / https://www.g07rc2.com.br/
</VirtualHost>

<VirtualHost *:443>
    ServerName www.g07rc2.com.br
    DocumentRoot /var/www/www

    SSLEngine on
    SSLCertificateFile /etc/ssl/certs/web.crt
    SSLCertificateKeyFile /etc/ssl/private/web.key
</VirtualHost>
```

## 5.4. Configurar a intranet

Crie:

```bash
vi /etc/apache2/sites-available/intranet.conf
```

Conteúdo:

```apache
<VirtualHost *:80>
    ServerName intranet.g07rc2.com.br
    Redirect permanent / https://intranet.g07rc2.com.br/
</VirtualHost>

<VirtualHost *:443>
    ServerName intranet.g07rc2.com.br
    DocumentRoot /var/www/intranet

    SSLEngine on
    SSLCertificateFile /etc/ssl/certs/web.crt
    SSLCertificateKeyFile /etc/ssl/private/web.key

    <Directory /var/www/intranet>
        AuthType Basic
        AuthName "Intranet g07rc2"
        AuthUserFile /etc/apache2/.htpasswd
        Require valid-user
    </Directory>
</VirtualHost>
```

## 5.5. Criar usuário e senha da intranet

```bash
htpasswd -c /etc/apache2/.htpasswd admin
```

Digite e confirme a senha.

Para adicionar outro usuário depois, não use `-c`:

```bash
htpasswd /etc/apache2/.htpasswd aluno
```

## 5.6. Habilitar os sites

```bash
a2dissite 000-default
a2ensite www intranet
apache2ctl configtest
```

Se aparecer `Syntax OK`:

```bash
systemctl restart apache2
systemctl enable apache2
systemctl status apache2
```

## 5.7. Testar

No cliente, abra:

- `https://www.g07rc2.com.br`
- `https://intranet.g07rc2.com.br`

O site público deve abrir diretamente. A intranet deve solicitar usuário e senha.

Sem autenticação válida, a resposta esperada é `401 Unauthorized`.

## 5.8. Consultar logs

```bash
tail -f /var/log/apache2/access.log
tail -f /var/log/apache2/error.log
```

**Observação:** os certificados `web.crt` e `web.key` precisam estar nos caminhos indicados. O certificado deve incluir os nomes DNS usados pelos sites.
