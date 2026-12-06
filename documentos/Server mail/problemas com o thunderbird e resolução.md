# Guia de Instalação e Configuração do Mozilla Thunderbird (Cliente Debian)

Este guia descreve o procedimento completo para instalar o cliente de e-mail **Mozilla Thunderbird** na estação cliente Debian (`172.16.0.50`), importar o certificado raiz da Autoridade Certificadora (CA) interna (`CA.crt`) e configurar uma conta do domínio `g07rc2.com.br` utilizando **IMAPS (porta 993)** e **SMTP com STARTTLS (porta 587)**.

---

## 1. Atualização de Pacotes e Instalação do Thunderbird

Na máquina cliente (com usuário `root` ou via `sudo`), atualize a lista de repositórios e instale o pacote do Thunderbird:

```bash
apt-get update
apt-get install thunderbird
```

*(Opcional)* Caso deseje a interface em português do Brasil, instale também o pacote de tradução:

```bash
apt-get install thunderbird-l10n-pt-br
```

Para abrir o Thunderbird pelo terminal sem manter o processo preso à janela do shell, execute (como usuário comum, ex.: `aluno`):

```bash
nohup thunderbird >/dev/null 2>&1 &
```

---

## 2. Importação do Certificado da CA Interna (`CA.crt`)

O Thunderbird utiliza um gerenciador de certificados próprio (NSS) separado do repositório do sistema operacional Debian. Para que o cliente confie nos certificados TLS emitidos pelo servidor de e-mail (`mail.g07rc2.com.br`), é obrigatório importar o certificado raiz da CA (`CA.crt` — **não** o certificado `web.crt` do Apache):

1. No Thunderbird, abra o menu **☰** (canto superior direito) e clique em **Settings** (*Configurações*).
2. No painel esquerdo, acesse **Privacy & Security** (*Privacidade e Segurança*).
3. Role até a seção **Certificates** (*Certificados*) e clique em **View Certificates...** (*Gerenciar certificados...*).
4. Na janela *Certificate Manager*, selecione a aba **Authorities** (*Autoridades*) e clique em **Import...** (*Importar...*).
5. Selecione o arquivo **`CA.crt`** (`CA Laboratorio g07rc2`).
6. Na caixa de diálogo de confiança, marque as opções:
   * **Trust this CA to identify websites** (*Confiar nesta CA para identificar sites*)
   * **Trust this CA to identify email users** (*Confiar nesta CA para identificar usuários de e-mail*)
7. Clique em **OK** para salvar e feche o gerenciador de certificados.

---

## 3. Configuração Manual da Conta de E-mail

Como o ambiente utiliza um domínio interno sem registros públicos de autoconfiguração, a conta deve ser configurada manualmente:

1. Na tela inicial do Thunderbird (ou em **Account Settings** > **Account Actions** > **Add Mail Account...**), preencha:
   * **Your full name:** Nome do usuário (ex.: `Ana`)
   * **Email address:** Endereço completo (ex.: `ana@g07rc2.com.br`)
   * **Password:** Senha do usuário cadastrada no servidor de e-mail
2. Clique em **Configure manually** (*Configurar manualmente*).
3. Preencha os parâmetros dos servidores exatamente conforme abaixo:

| Parâmetro | Incoming (Entrada - IMAP) | Outgoing (Saída - SMTP) |
| :--- | :--- | :--- |
| **Protocol** | `IMAP` | `SMTP` |
| **Hostname** | `mail.g07rc2.com.br` | `mail.g07rc2.com.br` |
| **Port** | `993` | `587` |
| **Connection security** | `SSL/TLS` | `STARTTLS` |
| **Authentication method** | `Normal password` | `Normal password` |
| **Username** | `ana` *(ou conforme usuário do sistema)* | `ana` *(ou conforme usuário do sistema)* |

4. Clique em **Re-test** (*Testar novamente*). O Thunderbird exibirá a confirmação verde de que as configurações do servidor `mail.g07rc2.com.br` foram validadas com sucesso.
5. Clique em **Done** (*Concluído*).

---

## 4. Comportamento Conhecido do Assistente (Alerta CalDAV/CardDAV)

> **Observação Técnica:** Após clicar em **Done**, o Thunderbird grava imediatamente a conta de e-mail (`IMAP`/`SMTP`) no perfil do usuário, mas executa uma etapa secundária automática para tentar descobrir calendários e agendas compartilhadas (**CalDAV/CardDAV**) consultando diretamente o domínio raiz via HTTPS (`https://g07rc2.com.br`).
>
> Como o domínio raiz aponta no DNS para o servidor web Apache (`172.16.0.1`) — cujo certificado digital foi emitido especificamente para `www.g07rc2.com.br` e `intranet.g07rc2.com.br` —, o assistente exibe uma janela de alerta de segurança (**Add Security Exception** com o aviso *"Wrong Site"* para `g07rc2.com.br`).
>
> **Solução:** Essa etapa refere-se apenas à sincronização opcional de calendários e **não afeta o serviço de e-mail**. Basta fechar a janela/reiniciar o Thunderbird: ao abrir novamente, o assistente é ignorado e a conta (`ana@g07rc2.com.br`) já estará carregada e pronta para uso.

---

## 5. Validação do Envio e Recebimento

1. **Recebimento (IMAPS - Porta 993):** Clique no botão **Get Messages** (*Baixar mensagens*) na barra superior da conta para sincronizar a caixa de entrada (*Inbox*) com o Dovecot sem alertas de certificado.
2. **Envio (SMTP/STARTTLS - Porta 587):** Clique em **New Message** (*Nova mensagem*), envie um e-mail de teste para o próprio endereço (`ana@g07rc2.com.br`) ou para outro usuário do domínio e confirme que a mensagem é enviada pelo Postfix e recebida na caixa de entrada.