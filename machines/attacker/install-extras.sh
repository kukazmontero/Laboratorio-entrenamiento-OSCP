#!/usr/bin/env bash
# Instala herramientas pesadas/opcionales bajo demanda.
set -e
echo "==> Instalando extras OSCP (metasploit, bloodhound.py)..."
apt-get update
apt-get install -y metasploit-framework || true
pip3 install --break-system-packages bloodhound 2>/dev/null || pipx install bloodhound-python || true
echo "==> Hecho. Recuerda: bloodhound-python, msfconsole disponibles."
