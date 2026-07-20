# start-lab.ps1 — Arranca el laboratorio OSCP
$ErrorActionPreference = "Stop"
Write-Host "==> Construyendo y levantando el laboratorio OSCP (el primer build tarda)..." -ForegroundColor Cyan
docker compose up -d --build
if ($LASTEXITCODE -ne 0) { Write-Host "!! Error. Revisa 'docker compose logs'." -ForegroundColor Red; exit 1 }
Write-Host ""; docker compose ps
Write-Host ""
Write-Host "======================================================================" -ForegroundColor Green
Write-Host "  Laboratorio OSCP LISTO." -ForegroundColor Green
Write-Host "  Entra a tu Kali:   docker exec -it oscp-attacker bash" -ForegroundColor Yellow
Write-Host "  Objetivos DMZ:     10.10.20.10 (web01)   10.10.20.20 (bof01)" -ForegroundColor Yellow
Write-Host "  AD interno oculto: 172.16.50.0/24 (dc01, files01) -> solo por pivoting" -ForegroundColor Yellow
Write-Host "  NOTA: dc01 (Samba AD) tarda ~30-60s en provisionar el dominio." -ForegroundColor DarkYellow
Write-Host "  Empieza por:       guides/00-introduccion-y-setup.md" -ForegroundColor Yellow
Write-Host "======================================================================" -ForegroundColor Green
