# Guia de Configuração de Ambiente e Captura de Pacotes (Trabalho de Redes)

Este guia reúne o passo a passo completo para resolver o conflito de máquinas virtuais duplicadas no VirtualBox, configurar a comunicação entre o **Servidor de Infraestrutura**, o **Servidor de E-mail** e o **Cliente Debian**, e realizar a captura e análise de pacotes `.pcap` usando o Wireshark.

---

## Parte 1: Resolver Conflito de UUID no VirtualBox

Como os dois servidores partiram da mesma imagem base (`.vdi`), ambos possuem o mesmo identificador único universal (**UUID**). Para rodar as duas máquinas simultaneamente sem erro de sobrescrita, mantemos a VM de Infraestrutura intacta e alteramos o identificador apenas do disco do Servidor de E-mail.

### 1. Organizar as pastas e limpar o VirtualBox
1. Feche completamente o VirtualBox.
2. Mantenha os arquivos em pastas separadas conforme definido:
   - **Infraestrutura (intacta):** `C:\Users\mateus\Documents\...`
   - **E-mail:** `C:\Users\mateus\Downloads\servidor_deb11-mail\`
3. Abra o VirtualBox, clique com o botão direito sobre qualquer VM duplicada que já esteja listada e selecione **Remover > Apenas remover** (não apague os arquivos do disco).

### 2. Alterar o UUID do disco `.vdi` do Servidor de E-mail
1. Abra o **Prompt de Comando (CMD)** no Windows.
2. Execute o comando abaixo apontando para o arquivo `.vdi` (o arquivo grande de vários gigabytes) da pasta de e-mail:

```cmd
"C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" internalcommands sethduuid "C:\Users\mateus\Downloads\servidor_deb11-mail\servidor_deb11-mail.vdi"
```

> **Dica:** Para evitar erros de digitação no caminho, digite o comando até `sethduuid ` (com um espaço no final), arraste o arquivo `.vdi` da pasta Downloads para dentro da janela do CMD e pressione **Enter**. O terminal deve exibir `UUID changed to: ...`.

### 3. Registrar as duas VMs no VirtualBox
1. **Servidor de Infraestrutura:** No menu superior do VirtualBox, clique em **Máquina > Adicionar** e selecione o arquivo `.vbox` dentro da pasta de Documentos.
2. **Servidor de E-mail:**
   - Clique em **Novo**, dê o nome `Servidor_Email`, selecione tipo **Linux** e versão **Debian (64-bit)**.
   - Na etapa de **Disco Rígido**, marque **Utilizar um arquivo de disco rígido virtual existente** e selecione o arquivo `.vdi` da pasta `Downloads` cujo UUID foi alterado.

---

## Parte 2: Configurar Placas de Rede e Endereço MAC

O servidor de infraestrutura atua como gateway (possuindo uma interface externa e uma interna), enquanto o servidor de e-mail fica isolado apenas na **Rede Interna**.

### 1. Verificar o nome da Rede Interna na Infraestrutura
1. Selecione a VM de **Infraestrutura** e abra **Configurações > Rede**.
2. Verifique qual adaptador está configurado como **Rede Interna** (geralmente o Adaptador 2) e anote o **Nome** exato dessa rede (ex: `intnet`).

### 2. Configurar rede e gerar novo MAC no Servidor de E-mail
1. Com a VM `Servidor_Email` **desligada**, abra **Configurações > Rede**.
2. Na aba **Adaptador 1**:
   - Marque **Habilitar placa de rede**.
   - Em **Conectado a**, selecione **Rede Interna**.
   - Em **Nome**, digite exatamente o mesmo nome usado na infraestrutura.
   - Clique na seta de **Avançado** e clique no ícone de atualização ao lado de **Endereço MAC** para gerar um novo MAC exclusivo.
3. Certifique-se de que os **Adaptadores 2, 3 e 4** estejam desmarcados e clique em **OK**.

---

## Parte 3: Ajustar IP Estático e Hostname no Debian 11 (E-mail)

Como o servidor de e-mail veio da mesma base, é necessário alterar seu IP e nome na rede para não haver conflito com o servidor de infraestrutura.

### 1. Identificar a interface e configurar o IP estático
1. Ligue o `Servidor_Email` e faça login como `root`.
2. Descubra o nome da interface de rede (pode ter mudado após a troca do MAC):
   ```bash
   ip a
   ```
3. Edite o arquivo de interfaces:
   ```bash
   nano /etc/network/interfaces
   ```
4. Configure o IP estático livre dentro da mesma sub-rede interna, apontando o `gateway` e o `dns-nameservers` para o IP interno do servidor de infraestrutura *(ajuste os números conforme a faixa usada pelo seu amigo)*:
   ```text
   auto enp0s3
   iface enp0s3 inet static
       address 192.168.10.2/24
       gateway 192.168.10.1
       dns-nameservers 192.168.10.1
   ```
5. Reinicie o serviço de rede e teste a conectividade com a infraestrutura:
   ```bash
   systemctl restart networking
   ping -c 3 192.168.10.1
   ```

### 2. Alterar o Hostname (Essencial para Postfix e Dovecot)
1. Edite o arquivo `/etc/hostname` e defina o nome do servidor de e-mail (ex: `mail`):
   ```bash
   echo "mail" > /etc/hostname
   ```
2. Edite o arquivo `/etc/hosts` e ajuste a linha `127.0.1.1` com o domínio do trabalho:
   ```bash
   nano /etc/hosts
   ```
   Exemplo de como deve ficar:
   ```text
   127.0.0.1       localhost
   127.0.1.1       mail.seudominio.local   mail
   ```
3. Aplique o novo hostname sem precisar reiniciar:
   ```bash
   hostname -F /etc/hostname
   hostname -f
   ```

---

## Parte 4: Capturar Pacotes `.pcap` no Cliente Debian (Wireshark)

Como o **Cliente Debian** possui interface gráfica e está conectado na mesma Rede Interna, você pode capturar e salvar os arquivos `.pcap` diretamente nele.

### 1. Instalar e liberar o Wireshark no Cliente Debian
Abra o terminal do **Cliente Debian** e execute:
```bash
sudo apt update && sudo apt install -y wireshark
```
*(Durante a instalação, quando perguntado se usuários não-root podem capturar pacotes, selecione **Sim / Yes**).*

Em seguida, adicione seu usuário ao grupo do Wireshark:
```bash
sudo usermod -aG wireshark $USER
```
*(Faça logout e login novamente na interface gráfica ou execute `sudo wireshark` no terminal).*

### 2. Passo a passo para gerar e salvar cada captura `.pcap`
1. Abra o **Wireshark** e dê duplo clique na interface de rede conectada à rede interna (ex: `enp0s3`).
2. Na barra superior (*Apply a display filter*), aplique o filtro do protocolo que deseja isolar e execute o teste correspondente no cliente:

| Protocolo | Filtro no Wireshark | Como gerar o tráfego no Cliente Debian |
| :--- | :--- | :--- |
| **DHCP** | `dhcp` | Abra outro terminal no cliente e rode:<br>`sudo dhclient -r && sudo dhclient` |
| **DNS** | `dns` | Abra outro terminal no cliente e consulte um domínio:<br>`nslookup mail.seudominio.local` ou `dig www.seudominio.local` |
| **HTTP (Apache)** | `http` | Acesse o endereço web do servidor no navegador do cliente. |
| **E-mail (SMTP/IMAP)** | `smtp \|\| imap` | Envie e receba uma mensagem pelo Thunderbird configurado com as contas do domínio. |

3. Assim que os pacotes aparecerem na tela, clique no botão **Stop** (quadrado vermelho no canto superior esquerdo).
4. Vá em **File > Save As**, escolha o formato **Wireshark/tcpdump/... - pcap** e salve com um nome descritivo (ex: `captura_dhcp.pcap`, `captura_dns.pcap`).

---

## Parte 5: O que Explicar no Relatório (Análise dos Pacotes)

Ao abrir os arquivos `.pcap` no Wireshark, expanda o painel intermediário (**Packet Details**) para extrair as informações que comprovam o funcionamento dos serviços:

### 1. Captura DHCP (Portas UDP 67 e 68 — Processo DORA)
Destaque os 4 pacotes sequenciais trocados entre cliente e servidor:
1. **DHCP Discover:** O cliente inicia sem IP (`0.0.0.0`) enviando uma mensagem em **broadcast** (`255.255.255.255`) na porta destino `67` procurando servidores DHCP ativos.
2. **DHCP Offer:** O servidor de infraestrutura responde oferecendo um endereço IP disponível da faixa configurada, junto com a máscara de sub-rede, gateway e servidor DNS.
3. **DHCP Request:** O cliente responde em broadcast aceitando formalmente o IP ofertado por aquele servidor específico.
4. **DHCP ACK:** O servidor confirma a concessão (*lease*) e registra o vínculo entre o endereço MAC do cliente e o IP entregue.

### 2. Captura DNS (Porta UDP 53)
Destaque os 2 pacotes da resolução de nomes:
1. **Standard query (A / MX):** O cliente envia uma consulta ao IP do servidor de infraestrutura (Bind9) perguntando qual endereço IP corresponde ao domínio digitado.
2. **Standard query response:** O servidor DNS responde apontando o IP interno correto do servidor web (Apache) ou do servidor de e-mail (Postfix/Dovecot) na seção **Answers**.

### 3. Captura E-mail — SMTP (Porta TCP 25) e IMAP (Porta TCP 143)
- **Envio (SMTP):** Mostre o handshake TCP (`SYN`, `SYN-ACK`, `ACK`) seguido dos comandos em texto claro `EHLO`, `MAIL FROM:` (remetente), `RCPT TO:` (destinatário) e `DATA` (corpo da mensagem entregue ao Postfix).
- **Leitura (IMAP):** Mostre a conexão do cliente na porta `143` autenticando no Dovecot (`LOGIN`) e sincronizando a caixa de entrada (`SELECT INBOX`, `FETCH`).