# 4. Certificados digitais — OpenSSL

## 4.1. Instalar o OpenSSL

No servidor:

```bash
apt-get update
apt-get install openssl
```

## 4.2. Criar a autoridade certificadora (CA)

```bash
mkdir -p /root/ca
cd /root/ca
```

Criar a chave privada:

```bash
openssl genrsa -out ca.key 4096
```

Criar o certificado da CA:

```bash
openssl req -x509 -new -nodes -key ca.key -sha256 -days 3650 -subj "/C=BR/O=g07rc2/OU=CA/CN=CA Laboratorio g07rc2" -out ca.crt
```

## 4.3. Criar o certificado do servidor web

Criar a chave:

```bash
openssl genrsa -out web.key 2048
```

Criar a solicitação:

```bash
openssl req -new -key web.key -subj "/CN=www.g07rc2.com.br" -out web.csr
```

Criar extensões para os nomes dos sites:

```bash
cat > web.ext <<'EOF'
subjectAltName = DNS:www.g07rc2.com.br, DNS:intranet.g07rc2.com.br
basicConstraints = CA:FALSE
keyUsage = digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth
EOF
```

Assinar com a CA:

```bash
openssl x509 -req -in web.csr -CA ca.crt -CAkey ca.key -CAcreateserial -out web.crt -days 825 -sha256 -extfile web.ext
```

## 4.4. Criar certificado para o nome do servidor de e-mail

```bash
openssl genrsa -out mail.key 2048
openssl req -new -key mail.key -subj "/CN=mail.g07rc2.com.br" -out mail.csr
openssl x509 -req -in mail.csr -CA ca.crt -CAkey ca.key -CAcreateserial -out mail.crt -days 825 -sha256
```

## 4.5. Copiar os arquivos para o Apache

```bash
cp web.crt /etc/ssl/certs/
cp web.key /etc/ssl/private/
chmod 600 /etc/ssl/private/web.key
```

## 4.6. Disponibilizar a CA ao cliente

No servidor:

```bash
cp ca.crt /home/aluno/ca-g07rc2.crt
chown aluno:aluno /home/aluno/ca-g07rc2.crt
chmod 644 /home/aluno/ca-g07rc2.crt
```

No cliente:

```bash
scp aluno@172.16.0.1:/home/aluno/ca-g07rc2.crt ~/
cp ~/ca-g07rc2.crt /usr/local/share/ca-certificates/
update-ca-certificates
```

**Importante:** `ca.key` é a chave privada da autoridade certificadora. Não a copie para o cliente. O certificado `ca.crt` é o arquivo que deve ser distribuído para validar os certificados assinados pela CA.
