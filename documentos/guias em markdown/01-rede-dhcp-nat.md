# 1. Rede, DHCP e NAT

## 1.1. Instalar pacotes

No servidor, como `root`:

```bash
apt-get update
apt-get install net-tools isc-dhcp-server iptables-persistent rsyslog
```

## 1.2. Configurar as interfaces

Edite:

```bash
vi /etc/network/interfaces
```

Configure:

```ini
auto lo
iface lo inet loopback

allow-hotplug enp0s3
iface enp0s3 inet dhcp

allow-hotplug enp0s8
iface enp0s8 inet static
    address 172.16.0.1
    netmask 255.255.0.0
```

- `enp0s3`: interface externa, recebe IP por DHCP.
- `enp0s8`: interface interna, IP fixo `172.16.0.1`.

Aplique e confira:

```bash
systemctl restart networking
ip a
```

## 1.3. Configurar o DHCP

Edite:

```bash
vi /etc/default/isc-dhcp-server
```

Configure:

```ini
INTERFACESv4="enp0s8"
INTERFACESv6=""
```

Edite:

```bash
vi /etc/dhcp/dhcpd.conf
```

Exemplo de configuração:

```conf
option domain-name "g07rc2.com.br";
option domain-name-servers 172.16.0.1, 8.8.8.8;

default-lease-time 600;
max-lease-time 7200;
ddns-update-style none;

subnet 172.16.0.0 netmask 255.255.0.0 {
    range 172.16.0.100 172.16.0.200;
    option routers 172.16.0.1;
    option broadcast-address 172.16.255.255;
}

host cliente {
    hardware ethernet COLOQUE_O_MAC_DO_CLIENTE;
    fixed-address 172.16.0.50;
}
```

Substitua `COLOQUE_O_MAC_DO_CLIENTE` pelo MAC real da placa do cliente. Consulte no cliente:

```bash
ip link show enp0s3
```

Verifique e inicie:

```bash
dhcpd -t
systemctl restart isc-dhcp-server
systemctl enable isc-dhcp-server
systemctl status isc-dhcp-server
```

## 1.4. Testar o DHCP no cliente

```bash
dhclient -r enp0s3
dhclient -v enp0s3
ip a
ip r
cat /etc/resolv.conf
```

O cliente deve receber o endereço reservado `172.16.0.50`, gateway `172.16.0.1` e DNS `172.16.0.1`.

Teste a rede interna:

```bash
ping 172.16.0.1
```

## 1.5. Configurar o NAT

No servidor, habilite o encaminhamento IPv4:

```bash
vi /etc/sysctl.conf
```

Adicione ou descomente:

```conf
net.ipv4.ip_forward=1
```

Aplique:

```bash
sysctl -p
```

Crie a regra NAT (considerando `enp0s3` como interface externa):

```bash
iptables -t nat -A POSTROUTING -s 172.16.0.0/16 -o enp0s3 -j MASQUERADE
```

Salve as regras:

```bash
iptables-save > /etc/iptables/rules.v4
```

Confira:

```bash
iptables -t nat -L -n -v
cat /etc/iptables/rules.v4
```

No cliente, teste a internet:

```bash
ping 8.8.8.8
```

## 1.6. Persistência

```bash
systemctl enable isc-dhcp-server
```

O `iptables-persistent` restaura as regras salvas em `/etc/iptables/rules.v4` durante a inicialização.
