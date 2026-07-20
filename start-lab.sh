#!/usr/bin/env bash
# start-lab.sh — Arranca el laboratorio OSCP (Linux / macOS / Git Bash)
set -e
echo "==> Construyendo y levantando el laboratorio OSCP (el primer build tarda)..."
docker compose up -d --build
echo ""
docker compose ps
cat <<'EOF'

======================================================================
  Laboratorio OSCP LISTO.
  Entra a tu Kali:   docker exec -it oscp-attacker bash
  Objetivos DMZ:     10.10.20.10 (web01)   10.10.20.20 (bof01)
  AD interno oculto: 172.16.50.0/24 (dc01, files01) -> solo por pivoting
  NOTA: dc01 (Samba AD) tarda ~60-80s en provisionar el dominio.
  Empieza por:       guides/00-introduccion-y-setup.md
======================================================================
EOF
