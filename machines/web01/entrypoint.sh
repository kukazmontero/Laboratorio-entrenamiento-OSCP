#!/usr/bin/env bash
set -e
# gunicorn arranca como root (para bindear el puerto 80) y baja los workers a webdev.
# Así, un RCE por SSTI cae como 'webdev' (bajo privilegio) -> hay que escalar.
cd /opt/webapp
exec gunicorn --bind 0.0.0.0:80 --user webdev --group webdev --workers 2 app:app
