# Logs e Análise do Servidor de E-mail (`/var/log/mail.log`)

## Registros Extraídos (`/var/log/mail.log`)

```text
Dec  6 08:39:45 mail dovecot: imap-login: Disconnected: Inactivity (no auth attempts in 180 secs): user=<>, rip=172.16.0.50, lip=172.16.0.2, TLS, session=<ecnbkPVhdqusEAAy>
Dec  6 08:42:03 mail postfix/submission/smtpd[1193]: connect from unknown[172.16.0.50]
Dec  6 08:46:08 mail postfix/submission/smtpd[1193]: lost connection after UNKNOWN from unknown[172.16.0.50]
Dec  6 08:46:08 mail postfix/submission/smtpd[1193]: disconnect from unknown[172.16.0.50] ehlo=1 starttls=1 unknown=0/3 commands=2/5
Dec  6 08:46:58 mail postfix/submission/smtpd[1193]: connect from unknown[172.16.0.50]
Dec  6 08:47:35 mail postfix/submission/smtpd[1193]: lost connection after STARTTLS from unknown[172.16.0.50]
Dec  6 08:47:35 mail postfix/submission/smtpd[1193]: disconnect from unknown[172.16.0.50] ehlo=1 starttls=1 commands=2
Dec  6 08:50:55 mail postfix/anvil[1195]: statistics: max connection rate 1/60s for (submission:172.16.0.50) at Dec  6 08:42:03
Dec  6 08:50:55 mail postfix/anvil[1195]: statistics: max connection count 1 for (submission:172.16.0.50) at Dec  6 08:42:03
Dec  6 08:50:55 mail postfix/anvil[1195]: statistics: max cache size 1 at Dec  6 08:42:03
Dec  6 08:53:27 mail postfix/submission/smtpd[1203]: connect from unknown[172.16.0.50]
Dec  6 08:53:27 mail postfix/submission/smtpd[1203]: improper command pipelining after EHLO from unknown[172.16.0.50]: QUIT\r\n
Dec  6 08:53:27 mail dovecot: imap-login: Aborted login (no auth attempts in 0 secs): user=<>, rip=172.16.0.50, lip=172.16.0.2, TLS, session=<70DiwfVhJpKsEAAy>
Dec  6 08:53:27 mail postfix/submission/smtpd[1203]: disconnect from unknown[172.16.0.50] ehlo=1 quit=1 commands=2
Dec  6 08:53:33 mail dovecot: imap-login: Login: user=<ana>, method=PLAIN, rip=172.16.0.50, lip=172.16.0.2, mpid=1209, TLS, session=<c/I0wvVhKpKsEAAy>
Dec  6 08:53:33 mail dovecot: imap(ana)<1209><c/I0wvVhKpKsEAAy>: Logged out in=9 out=474 deleted=0 expunged=0 trashed=0 hdr_count=0 hdr_bytes=0 body_count=0 body_bytes=0
Dec  6 08:53:33 mail dovecot: imap-login: Login: user=<ana>, method=PLAIN, rip=172.16.0.50, lip=172.16.0.2, mpid=1212, TLS, session=<rmY8wvVhMpKsEAAy>
Dec  6 08:53:34 mail dovecot: imap-login: Login: user=<ana>, method=PLAIN, rip=172.16.0.50, lip=172.16.0.2, mpid=1213, TLS, session=<IaI+wvVhPpKsEAAy>
Dec  6 08:56:48 mail postfix/anvil[1206]: statistics: max connection rate 1/60s for (submission:172.16.0.50) at Dec  6 08:53:27
Dec  6 08:56:48 mail postfix/anvil[1206]: statistics: max connection count 1 for (submission:172.16.0.50) at Dec  6 08:53:27
Dec  6 08:56:48 mail postfix/anvil[1206]: statistics: max cache size 1 at Dec  6 08:53:27
Dec  6 08:57:49 mail dovecot: imap(ana)<1213><IaI+wvVhPpKsEAAy>: Connection closed (IDLE running for 0.001 + waiting input for 15.192 secs, 2 B in + 10 B out, state=wait-input) in=126 out=1052 deleted=0 expunged=0 trashed=0 hdr_count=0 hdr_bytes=0 body_count=0 body_bytes=0
Dec  6 08:57:49 mail dovecot: imap(ana)<1212><rmY8wvVhMpKsEAAy>: Connection closed (list finished 255.529 secs ago) in=215 out=929 deleted=0 expunged=0 trashed=0 hdr_count=0 hdr_bytes=0 body_count=0 body_bytes=0
Dec  6 09:00:41 mail dovecot: imap-login: Disconnected (no auth attempts in 0 secs): user=<>, rip=172.16.0.50, lip=172.16.0.2, TLS, session=<58y/2/VhIJasEAAy>
Dec  6 09:01:59 mail dovecot: imap-login: Login: user=<ana>, method=PLAIN, rip=172.16.0.50, lip=172.16.0.2, mpid=1227, TLS, session=<GWhe4PVhfL2sEAAy>
Dec  6 09:01:59 mail dovecot: imap-login: Login: user=<ana>, method=PLAIN, rip=172.16.0.50, lip=172.16.0.2, mpid=1228, TLS, session=<+jJf4PVhiL2sEAAy>
Dec  6 09:03:45 mail postfix/submission/smtpd[1229]: connect from unknown[172.16.0.50]
Dec  6 09:03:45 mail postfix/submission/smtpd[1229]: CD418DF9F3: client=unknown[172.16.0.50], sasl_method=PLAIN, sasl_username=ana
Dec  6 09:03:45 mail postfix/cleanup[1235]: CD418DF9F3: message-id=<541d97a2-5db9-4637-ba7e-543576458c1c@g07rc2.com.br>
Dec  6 09:03:45 mail postfix/qmgr[1137]: CD418DF9F3: from=<ana@g07rc2.com.br>, size=548, nrcpt=1 (queue active)
Dec  6 09:03:45 mail postfix/local[1236]: CD418DF9F3: to=<ana@g07rc2.com.br>, relay=local, delay=0.02, delays=0.01/0/0/0, dsn=2.0.0, status=sent (delivered to maildir)
Dec  6 09:03:45 mail postfix/qmgr[1137]: CD418DF9F3: removed
Dec  6 09:03:50 mail postfix/submission/smtpd[1229]: disconnect from unknown[172.16.0.50] ehlo=2 starttls=1 auth=1 mail=1 rcpt=1 data=1 quit=1 commands=8
Dec  6 09:07:11 mail postfix/anvil[1231]: statistics: max connection rate 1/60s for (submission:172.16.0.50) at Dec  6 09:03:45
Dec  6 09:07:11 mail postfix/anvil[1231]: statistics: max connection count 1 for (submission:172.16.0.50) at Dec  6 09:03:45
Dec  6 09:07:11 mail postfix/anvil[1231]: statistics: max cache size 1 at Dec  6 09:03:45
Dec  6 09:08:36 mail dovecot: imap-login: Login: user=<bia>, method=PLAIN, rip=172.16.0.50, lip=172.16.0.2, mpid=1242, TLS, session=<JF4C+PVh7o2sEAAy>
Dec  6 09:08:36 mail dovecot: imap(bia)<1242><JF4C+PVh7o2sEAAy>: Logged out in=9 out=474 deleted=0 expunged=0 trashed=0 hdr_count=0 hdr_bytes=0 body_count=0 body_bytes=0
Dec  6 09:08:36 mail dovecot: imap-login: Login: user=<bia>, method=PLAIN, rip=172.16.0.50, lip=172.16.0.2, mpid=1245, TLS, session=<6sUF+PVh+I2sEAAy>
Dec  6 09:08:36 mail dovecot: imap-login: Login: user=<bia>, method=PLAIN, rip=172.16.0.50, lip=172.16.0.2, mpid=1246, TLS, session=<Lu8G+PVhCI6sEAAy>
Dec  6 09:11:09 mail postfix/submission/smtpd[1250]: connect from unknown[172.16.0.50]
Dec  6 09:11:10 mail postfix/submission/smtpd[1250]: 15190DF9F3: client=unknown[172.16.0.50], sasl_method=PLAIN, sasl_username=ana
Dec  6 09:11:10 mail postfix/cleanup[1255]: 15190DF9F3: message-id=<dc780bd0-1e6b-4b02-8c1b-063bb31499bb@g07rc2.com.br>
Dec  6 09:11:10 mail postfix/qmgr[1137]: 15190DF9F3: from=<ana@g07rc2.com.br>, size=544, nrcpt=1 (queue active)
Dec  6 09:11:10 mail postfix/local[1256]: 15190DF9F3: to=<bia@g07rc2.com.br>, relay=local, delay=0.03, delays=0.03/0/0/0, dsn=2.0.0, status=sent (delivered to maildir)
Dec  6 09:11:10 mail postfix/qmgr[1137]: 15190DF9F3: removed
Dec  6 09:11:15 mail postfix/submission/smtpd[1250]: disconnect from unknown[172.16.0.50] ehlo=2 starttls=1 auth=1 mail=1 rcpt=1 data=1 quit=1 commands=8
Dec  6 09:14:35 mail postfix/anvil[1252]: statistics: max connection rate 1/60s for (submission:172.16.0.50) at Dec  6 09:11:09
Dec  6 09:14:35 mail postfix/anvil[1252]: statistics: max connection count 1 for (submission:172.16.0.50) at Dec  6 09:11:09
Dec  6 09:14:35 mail postfix/anvil[1252]: statistics: max cache size 1 at Dec  6 09:11:09
```

## Análise dos Logs do Servidor de E-mail (`/var/log/mail.log`)

O registro extraído do servidor de correio (`172.16.0.2`) comprova o funcionamento integrado dos serviços **Postfix** (envio e entrega via SMTP) e **Dovecot** (acesso às caixas postais via IMAPS) a partir da estação cliente (`172.16.0.50`):

1. **Testes Iniciais de Conexão e TLS (08:39 às 08:53)**
   * As primeiras entradas (`Disconnected: Inactivity` no Dovecot e `lost connection after STARTTLS` no Postfix) correspondem aos testes manuais realizados via `openssl s_client` nas portas **993** e **587** para validar a negociação criptográfica TLS antes da configuração do cliente gráfico.
   * Às `08:53:27`, o registro `improper command pipelining after EHLO ... QUIT` e `Aborted login` reflete a sondagem inicial feita pelo assistente do Thunderbird ao detectar as portas do servidor.

2. **Autenticação Segura via IMAPS — Dovecot (08:53 e 09:08)**
   * O Dovecot registra a autenticação bem-sucedida dos usuários locais **`ana`** (`08:53:33`) e **`bia`** (`09:08:36`) através do método `PLAIN` protegido por túnel criptográfico **TLS** (`imap-login: Login: user=<ana>, method=PLAIN, rip=172.16.0.50, lip=172.16.0.2, TLS`), comprovando que as credenciais nunca trafegam em texto claro pela rede.

3. **Envio Autenticado e Entrega Local — Postfix (09:03 e 09:11)**
   * **Teste de autoenvio (`09:03:45` — Fila `CD418DF9F3`):** O cliente `172.16.0.50` conecta-se ao serviço `postfix/submission/smtpd` (porta 587), negocia criptografia (`starttls=1`) e autentica-se via SASL como `ana` (`sasl_method=PLAIN, sasl_username=ana`). O gerenciador de filas (`postfix/qmgr`) processa a mensagem de `ana@g07rc2.com.br` para `ana@g07rc2.com.br` e o agente de entrega local (`postfix/local`) grava o e-mail no diretório da usuária com sucesso (`dsn=2.0.0, status=sent (delivered to maildir)`).
   * **Envio entre usuários (`09:11:09` — Fila `15190DF9F3`):** A usuária `ana@g07rc2.com.br` autentica-se novamente via STARTTLS/SASL e envia uma mensagem para `bia@g07rc2.com.br`. O Postfix valida o remetente, enfileira a mensagem e conclui a entrega no `Maildir` de destino (`status=sent (delivered to maildir)`), encerrando a sessão SMTP de forma limpa (`commands=8`).