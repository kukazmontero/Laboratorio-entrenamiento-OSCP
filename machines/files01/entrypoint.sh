#!/usr/bin/env bash
set -e

# Usuario Samba svc_web con la misma password que en el dominio (reutilización)
if [ ! -f /var/lib/samba/.smbinit ]; then
    (echo 'Webpass123!'; echo 'Webpass123!') | smbpasswd -a -s svc_web
    mkdir -p /var/lib/samba && touch /var/lib/samba/.smbinit
fi

# SSH en segundo plano
/usr/sbin/sshd

echo "==> files01: SMB (:445) y SSH (:22) arriba."
# Samba en primer plano
exec smbd --foreground --no-process-group
