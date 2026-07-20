FROM debian:12-slim

# ─────────────────────────────────────────────────────────────────────────────
#  dc01 — Domain Controller de Active Directory (Samba AD DC) · CORP.LOCAL
#  Vulnerabilidades de dominio para practicar:
#    - AS-REP roasting (usuario jgarcia sin preauth de Kerberos)
#    - Kerberoasting (svc_sql con SPN)
#    - Cuenta de servicio sobre-privilegiada (svc_sql en Domain Admins)
#    - Shares SMB con control de acceso por grupo (Domain Users / Domain Admins)
# ─────────────────────────────────────────────────────────────────────────────

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
        samba samba-ad-provision samba-dsdb-modules samba-vfs-modules \
        smbclient winbind libnss-winbind \
        krb5-user krb5-config ldb-tools ldap-utils \
        python3 dnsutils procps iproute2 vim-tiny \
    && rm -rf /var/lib/samba/* /etc/samba/smb.conf \
    && rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY shares.conf /opt/shares.conf
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 53 88 135 139 389 445 464 636 3268
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
