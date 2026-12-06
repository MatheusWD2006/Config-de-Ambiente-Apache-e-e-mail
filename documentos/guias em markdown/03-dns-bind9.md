# 3. DNS — BIND9

## 3.1. Instalar

No servidor:

```bash
apt-get update
apt-get install bind9 bind9-utils dnsutils
```

## 3.2. Configurar encaminhador DNS

Edite:

```bash
vi /etc/bind/named.conf.options
```

Dentro do bloco `options`, configure o encaminhador:

```conf
forwarders {
    8.8.8.8;
};
```

## 3.3. Declarar as zonas

Edite:

```bash
vi /etc/bind/named.conf.local
```

Adicione:

```conf
zone "g07rc2.com.br" {
    type primary;
    file "/etc/bind/db.g07rc2.com.br";
};

zone "16.172.in-addr.arpa" {
    type primary;
    file "/etc/bind/db.172.16.rev";
};
```

## 3.4. Criar a zona direta

Crie:

```bash
vi /etc/bind/db.g07rc2.com.br
```

Conteúdo:

```dns
$TTL 604800
@ IN SOA infra.g07rc2.com.br. root.g07rc2.com.br. (
    20261129
    604800
    86400
    2419200
    604800
)

@        IN NS infra.g07rc2.com.br.
@        IN MX 10 mail.g07rc2.com.br.
@        IN A 172.16.0.1
infra    IN A 172.16.0.1
www      IN A 172.16.0.1
intranet IN A 172.16.0.1
mail     IN A 172.16.0.2
```

## 3.5. Criar a zona reversa

Copie o arquivo de exemplo:

```bash
cp /etc/bind/db.127 /etc/bind/db.172.16.rev
vi /etc/bind/db.172.16.rev
```

Configure:

```dns
$TTL 604800
@ IN SOA infra.g07rc2.com.br. root.g07rc2.com.br. (
    20261129
    604800
    86400
    2419200
    604800
)

@   IN NS infra.g07rc2.com.br.
1.0 IN PTR infra.g07rc2.com.br.
2.0 IN PTR mail.g07rc2.com.br.
```

## 3.6. Verificar e iniciar o DNS

```bash
named-checkconf
named-checkzone g07rc2.com.br /etc/bind/db.g07rc2.com.br
named-checkzone 16.172.in-addr.arpa /etc/bind/db.172.16.rev
```

As zonas devem retornar `OK`.

```bash
systemctl restart named
systemctl enable named
systemctl status named
```

## 3.7. Testar no servidor ou cliente

```bash
dig @172.16.0.1 www.g07rc2.com.br
dig @172.16.0.1 g07rc2.com.br MX
dig @172.16.0.1 -x 172.16.0.1
```

No cliente, o DNS deve apontar para `172.16.0.1`. Confira:

```bash
cat /etc/resolv.conf
```

Se necessário, configure temporariamente:

```conf
search g07rc2.com.br
nameserver 172.16.0.1
```

**Observação:** o registro MX aponta para `mail.g07rc2.com.br`, mas os prints não demonstram a instalação de um serviço SMTP/IMAP.
