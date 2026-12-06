# 6. Cliente, testes e reinicialização

## 6.1. Preparar o cliente

No Debian cliente:

```bash
apt-get update
apt-get install openssh-client dnsutils iputils-ping
```

A interface interna deve estar configurada para obter IP por DHCP.

## 6.2. Solicitar endereço DHCP

```bash
dhclient -r enp0s3
dhclient -v enp0s3
```

Conferir endereço, rota e DNS:

```bash
ip a
ip r
cat /etc/resolv.conf
```

Valores esperados no cenário:

- IP do cliente: `172.16.0.50`
- Gateway: `172.16.0.1`
- DNS: `172.16.0.1`

## 6.3. Testar conectividade

```bash
ping 172.16.0.1
ping 8.8.8.8
```

O primeiro testa a rede interna. O segundo testa o acesso externo por IP.

## 6.4. Testar DNS

```bash
dig www.g07rc2.com.br
dig intranet.g07rc2.com.br
dig g07rc2.com.br MX
dig -x 172.16.0.1
```

## 6.5. Testar SSH

```bash
ssh aluno@172.16.0.1
```

## 6.6. Testar HTTPS com OpenSSL

Teste a conexão TLS:

```bash
openssl s_client -connect www.g07rc2.com.br:443 -servername www.g07rc2.com.br
```

Para validar usando a CA instalada:

```bash
openssl s_client -connect www.g07rc2.com.br:443 -servername www.g07rc2.com.br -CAfile /usr/local/share/ca-certificates/ca-g07rc2.crt -verify_return_error
```

Procure o resultado:

```text
Verify return code: 0 (ok)
```

Para enviar uma requisição HTTP pela conexão TLS:

```bash
openssl s_client -quiet -connect www.g07rc2.com.br:443 -servername www.g07rc2.com.br
```

Digite:

```http
GET / HTTP/1.1
Host: www.g07rc2.com.br
Connection: close
```

Pressione Enter duas vezes.

## 6.7. Conferir serviços no servidor

Depois de reiniciar o servidor, confira:

```bash
systemctl status isc-dhcp-server
systemctl status ssh
systemctl status named
systemctl status apache2
```

Confira também:

```bash
ip a
ip r
sysctl net.ipv4.ip_forward
iptables -t nat -L -n -v
cat /etc/iptables/rules.v4
```

## 6.8. Habilitar inicialização automática

No servidor:

```bash
systemctl enable isc-dhcp-server
systemctl enable ssh
systemctl enable named
systemctl enable apache2
```

Reinicie:

```bash
reboot
```

Após a inicialização, repita os testes de DHCP, ping, DNS, SSH e acesso aos sites.

**Observação:** o arquivo `/etc/resolv.conf` do cliente pode ser atualizado automaticamente pelo DHCP. Se o DNS não estiver correto, confira a configuração entregue pelo servidor DHCP.
