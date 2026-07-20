# stop-lab.ps1 — Apaga el laboratorio OSCP
param([switch]$Wipe)
if ($Wipe) {
    Write-Host "==> Apagando y ELIMINANDO datos (reset total)..." -ForegroundColor Yellow
    docker compose down -v
} else {
    Write-Host "==> Apagando el laboratorio..." -ForegroundColor Cyan
    docker compose down
}
Write-Host "Listo." -ForegroundColor Green
