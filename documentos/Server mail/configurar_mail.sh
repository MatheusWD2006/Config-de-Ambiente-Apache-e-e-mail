#!/bin/bash
# ============================================================================
# configurar_mail.sh - Servidor de e-mail (Postfix + Dovecot)
# Trabalho Final de Redes de Computadores 2 - Grupo 07 - dominio g07rc2.com.br
#
# RODAR NA MAQUINA DE E-MAIL, como root:   bash configurar_mail.sh
#
# O que o script faz:
#   1. Instala o certificado (se mail.crt e mail.key estiverem em /tmp) e confere
#   2. Configura o Postfix (main.cf e submission/587 no master.cf)
#   3. Configura o Dovecot (arquivo /etc/dovecot/conf.d/99-g07rc2.conf)
#   4. Cria as contas ana e bia (pede a senha de cada uma)
#   5. Reinicia e habilita os servicos e mostra a verificacao
#
# O que precisa estar pronto ANTES (guia_email.md, secoes 5 a 7):
#   - Hostname, IP fixo e DNS do e-mail configurados
#   - Pacotes instalados: postfix e dovecot-imapd
#   - mail.crt e mail.key enviados da infra para /tmp (ou ja instalados em
#     /etc/ssl/certs/mail.crt e /etc/ssl/private/mail.key)
#
# Pode rodar mais de uma vez: ele refaz a configuracao sem duplicar nada.
# Nenhuma senha fica gravada neste script.
# ============================================================================

export PATH=$PATH:/sbin:/bin:/usr/sbin:/usr/bin

DOMINIO="g07rc2.com.br"
HOST="mail.${DOMINIO}"
CRT="/etc/ssl/certs/mail.crt"
KEY="/etc/ssl/private/mail.key"
CONTAS="ana bia"

erro() { echo "ERRO: $*" >&2; exit 1; }
ok()   { echo "[ok] $*"; }

# ---------------------------------------------------------------- verificacoes
[ "$(id -u)" -eq 0 ] || erro "rode como root (digite: su -)"
command -v postconf >/dev/null 2>&1 || erro "Postfix nao instalado (apt-get install postfix)"
command -v doveconf >/dev/null 2>&1 || erro "Dovecot nao instalado (apt-get install dovecot-imapd)"
[ "$(hostname -f 2>/dev/null)" = "$HOST" ] || echo "AVISO: 'hostname -f' nao mostra $HOST (confira /etc/hosts e hostnamectl)."

# ------------------------------------------------------------- 1) certificado
if [ -f /tmp/mail.crt ] && [ -f /tmp/mail.key ]; then
    mv /tmp/mail.crt "$CRT"
    mv /tmp/mail.key "$KEY"
    chown root:root "$CRT"
    chown root:ssl-cert "$KEY"
    chmod 644 "$CRT"
    chmod 640 "$KEY"
    ok "certificado e chave instalados a partir de /tmp"
fi

[ -f "$CRT" ] || erro "falta $CRT (envie da infra: scp /root/ca/mail.crt /root/ca/mail.key aluno@172.16.0.2:/tmp/)"
[ -f "$KEY" ] || erro "falta $KEY"

M1=$(openssl x509 -noout -modulus -in "$CRT" 2>/dev/null | md5sum)
M2=$(openssl rsa  -noout -modulus -in "$KEY" 2>/dev/null | md5sum)
[ "$M1" = "$M2" ] || erro "a chave $KEY nao pertence ao certificado $CRT"
openssl x509 -in "$CRT" -noout -ext subjectAltName 2>/dev/null | grep -q "$HOST" \
    || erro "o certificado nao tem DNS:$HOST no subjectAltName"
ok "certificado confere (chave corresponde e nome $HOST presente)"

# -------------------------------------------------------- copias de seguranca
bkp() { [ -f "$1.g07rc2.bkp" ] || cp -a "$1" "$1.g07rc2.bkp"; }
bkp /etc/postfix/main.cf
bkp /etc/postfix/master.cf

# ----------------------------------------------------------------- 2) Postfix
postconf -e "myhostname = $HOST"
postconf -e "mydomain = $DOMINIO"
postconf -e 'myorigin = $mydomain'
postconf -e 'mydestination = $myhostname, $mydomain, localhost'
postconf -e 'inet_interfaces = all'
postconf -e 'mynetworks = 127.0.0.0/8'
postconf -e 'home_mailbox = Maildir/'
postconf -e "smtpd_tls_cert_file = $CRT"
postconf -e "smtpd_tls_key_file = $KEY"
postconf -e 'smtpd_tls_security_level = may'
postconf -e 'smtpd_tls_auth_only = yes'
postconf -e 'smtpd_sasl_type = dovecot'
postconf -e 'smtpd_sasl_path = private/auth'
postconf -e 'smtpd_sasl_auth_enable = yes'
postconf -e 'smtpd_recipient_restrictions = permit_sasl_authenticated, reject_unauth_destination'

# porta 587 (submission): TLS e login obrigatorios
postconf -M submission/inet="submission inet n - y - - smtpd"
postconf -P "submission/inet/syslog_name=postfix/submission"
postconf -P "submission/inet/smtpd_tls_security_level=encrypt"
postconf -P "submission/inet/smtpd_sasl_auth_enable=yes"

postfix check || erro "erro de sintaxe no Postfix (veja a mensagem acima)"
ok "Postfix configurado"

# ----------------------------------------------------------------- 3) Dovecot
# Um arquivo so, lido depois dos arquivos 10-*.conf: o que estiver aqui vale.
cat > /etc/dovecot/conf.d/99-g07rc2.conf <<'EOF'
# Grupo 07 - g07rc2.com.br
protocols = imap
mail_location = maildir:~/Maildir

disable_plaintext_auth = yes
auth_mechanisms = plain login

ssl = required
ssl_cert = </etc/ssl/certs/mail.crt
ssl_key = </etc/ssl/private/mail.key

service auth {
  unix_listener /var/spool/postfix/private/auth {
    mode = 0660
    user = postfix
    group = postfix
  }
}
EOF

doveconf -n >/dev/null 2>&1 || { doveconf -n >/dev/null; erro "erro de sintaxe no Dovecot (veja a mensagem acima)"; }
ok "Dovecot configurado (/etc/dovecot/conf.d/99-g07rc2.conf)"

# ------------------------------------------------------------------ 4) contas
for u in $CONTAS; do
    if id "$u" >/dev/null 2>&1; then
        ok "conta $u ja existe"
    else
        echo "Criando a conta $u (digite a senha quando pedir; o resto pode ficar em branco com Enter)"
        adduser --gecos "" "$u" || erro "nao foi possivel criar a conta $u"
    fi
done

# ----------------------------------------------------------------- 5) servicos
service postfix restart
service dovecot restart
systemctl enable postfix dovecot >/dev/null 2>&1
sleep 2

echo
echo "================ VERIFICACAO ================"
echo "--- servicos:"
systemctl is-active postfix dovecot
echo "--- portas (esperado: 25, 587 e 993):"
ss -tlnp | grep -E ':(25|587|993)[[:space:]]'
echo "--- socket de autenticacao Postfix <-> Dovecot:"
ls -l /var/spool/postfix/private/auth
echo "--- contas:"
getent passwd $CONTAS
echo "============================================="
echo
echo "Pronto. Para o documento com os prints, tire print de:"
echo "  postconf -n      doveconf -n      ss -tlnp      getent passwd ana bia"
echo "Proximo passo: configurar o Thunderbird no cliente (guia_email.md, secao 11)."
