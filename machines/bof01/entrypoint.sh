#!/usr/bin/env bash
set -e
# El servicio corre como 'bofsvc' (bajo privilegio). Explotar el BOF da
# ejecución de código como este usuario -> leer /flag.txt.
echo "[*] Arrancando Acme License Server (BOF lab) en :9999 como bofsvc"
exec setpriv --reuid=bofsvc --regid=bofsvc --clear-groups /usr/local/bin/bofserver
