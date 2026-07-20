#!/usr/bin/env bash
set -e

REALM="CORP.LOCAL"
DOMAIN="CORP"
DA_PASS='Str0ngD0m41nP@ss2024!'
MARKER=/var/lib/samba/.provisioned

if [ ! -f "$MARKER" ]; then
    echo "==> Provisionando el dominio $REALM (puede tardar ~30s)..."
    rm -f /etc/samba/smb.conf

    # xattr_tdb redirige los xattr (incl. security.NTACL) a un tdb, evitando el
    # fallo de ACL de SYSVOL en contenedores. dfs_samba4 es obligatorio en el DC.
    samba-tool domain provision \
        --realm="$REALM" \
        --domain="$DOMAIN" \
        --server-role=dc \
        --dns-backend=SAMBA_INTERNAL \
        --adminpass="$DA_PASS" \
        --option="dns forwarder=8.8.8.8" \
        --option="vfs objects = dfs_samba4 acl_xattr xattr_tdb" \
        --option="xattr_tdb:file = /var/lib/samba/xattr.tdb"

    cp /var/lib/samba/private/krb5.conf /etc/krb5.conf

    # Política de contraseñas relajada (permite passwords débiles crackeables)
    samba-tool domain passwordsettings set --complexity=off \
        --history-length=0 --min-pwd-age=0 --max-pwd-age=0 --min-pwd-length=1

    echo "==> Creando usuarios del dominio..."
    samba-tool user create svc_web  'Webpass123!'   --description="Cuenta de servicio de la web"
    samba-tool user create jgarcia  'sunshine'      --given-name="Julia"  --surname="Garcia"
    samba-tool user create mrossi   'Autumn2023!'   --given-name="Marco"  --surname="Rossi"
    samba-tool user create svc_sql  'letmein'       --description="Cuenta de servicio SQL"

    echo "==> Kerberoasting: SPN en svc_sql..."
    samba-tool spn add MSSQLSvc/dc01.corp.local:1433 svc_sql

    echo "==> Misconfig: svc_sql en Domain Admins..."
    samba-tool group addmembers "Domain Admins" svc_sql

    echo "==> Shares con flags..."
    mkdir -p /srv/shares/corp /srv/shares/it-admin
    printf '%s\n' \
        'Bienvenido a la intranet de Acme Corp.' '' \
        'FLAG-DC01-USER{d0m41n_f00th0ld_v14_r04st1ng_0r_l00t}' '' \
        'Recordatorio: la cuenta de servicio SQL (svc_sql) gestiona la base de datos.' \
        > /srv/shares/corp/welcome.txt
    printf '%s\n' \
        'DOCUMENTO RESTRINGIDO — Solo Domain Admins' '' \
        'FLAG-DC01-DA{d0m41n_4dm1n_dcsync_g4m3_0v3r}' '' \
        'Credenciales de recuperacion del DC guardadas en el vault fisico.' \
        > /srv/shares/it-admin/da_secret.txt
    chmod -R 755 /srv/shares
    cat /opt/shares.conf >> /etc/samba/smb.conf

    # Arranca samba temporalmente para aplicar el cambio de AS-REP vía LDAPS.
    # El DC exige transporte cifrado -> LDAPS (636). Esperamos a que esté listo.
    echo "==> Arranque temporal para configurar AS-REP roasting..."
    samba --foreground --no-process-group &
    SPID=$!
    export LDAPTLS_REQCERT=never
    JDN=""
    for i in $(seq 1 40); do
        JDN=$(ldapsearch -x -LLL -H ldaps://localhost -D "Administrator@corp.local" -w "$DA_PASS" \
              -b "DC=corp,DC=local" "(sAMAccountName=jgarcia)" dn 2>/dev/null | sed -n 's/^dn: //p' | head -1)
        [ -n "$JDN" ] && break
        sleep 1
    done

    # AS-REP roasting: jgarcia SIN preauth (userAccountControl 512 + 0x400000 = 4194816)
    echo "==> Configurando AS-REP roasting en jgarcia ($JDN)..."
    if [ -n "$JDN" ]; then
        for attempt in 1 2 3; do
            if ldapmodify -x -H ldaps://localhost -D "Administrator@corp.local" -w "$DA_PASS" <<EOF 2>/dev/null
dn: $JDN
changetype: modify
replace: userAccountControl
userAccountControl: 4194816
EOF
            then echo "   preauth desactivada en jgarcia"; break; fi
            sleep 2
        done
    else
        echo "AVISO: no se encontró el DN de jgarcia"
    fi

    touch "$MARKER"
    echo "==> Dominio provisionado. Deteniendo arranque temporal..."
    kill "$SPID" 2>/dev/null || true
    wait "$SPID" 2>/dev/null || true
    sleep 2
fi

echo "==> Arrancando Samba AD DC ($REALM)..."
exec samba --foreground --no-process-group
