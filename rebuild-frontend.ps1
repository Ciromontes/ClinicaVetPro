# =====================================================
# Reconstruir solo Frontend (2-3 minutos)
# =====================================================

Write-Host "`n[REBUILD FRONTEND] Aplicando configuracion Vite..." -ForegroundColor Cyan
Write-Host "================================================`n" -ForegroundColor Cyan

cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro

Write-Host "[PASO 1] Deteniendo frontend..." -ForegroundColor Yellow
docker compose stop vetcare-frontend
docker compose rm -f vetcare-frontend
Write-Host "  [OK] Frontend detenido`n" -ForegroundColor Green

Write-Host "[PASO 2] Reconstruyendo frontend (2-3 min)..." -ForegroundColor Yellow
Write-Host "  (npm install + npm build + Docker build)`n" -ForegroundColor Gray
docker compose build --no-cache vetcare-frontend

if ($LASTEXITCODE -ne 0) {
    Write-Host "  [ERROR] Error en build del frontend" -ForegroundColor Red
    exit 1
}
Write-Host "  [OK] Frontend reconstruido`n" -ForegroundColor Green

Write-Host "[PASO 3] Levantando frontend..." -ForegroundColor Yellow
docker compose up -d vetcare-frontend
Start-Sleep -Seconds 10
Write-Host "  [OK] Frontend iniciado`n" -ForegroundColor Green

Write-Host "[PASO 4] Reiniciando nginx..." -ForegroundColor Yellow
docker compose restart vetcare-nginx
Start-Sleep -Seconds 5
Write-Host "  [OK] Nginx reiniciado`n" -ForegroundColor Green

Write-Host "[PASO 5] Verificando servicios..." -ForegroundColor Yellow
docker compose ps

Write-Host "`n[PASO 6] Probando endpoints..." -ForegroundColor Yellow

Write-Host "  1. Landing (/) : " -ForegroundColor Cyan -NoNewline
try {
    $r = Invoke-WebRequest -Uri "http://localhost/" -TimeoutSec 3 -UseBasicParsing
    Write-Host "[OK] ($($r.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "[ERROR]" -ForegroundColor Red
}

Write-Host "  2. API (/api/actuator/health) : " -ForegroundColor Cyan -NoNewline
try {
    $r = Invoke-WebRequest -Uri "http://localhost/api/actuator/health" -TimeoutSec 3 -UseBasicParsing
    Write-Host "[OK] ($($r.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "[ERROR]" -ForegroundColor Red
}

Write-Host "  3. Frontend (/app) : " -ForegroundColor Cyan -NoNewline
try {
    $r = Invoke-WebRequest -Uri "http://localhost/app" -TimeoutSec 3 -UseBasicParsing
    Write-Host "[OK] ($($r.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "[ERROR]" -ForegroundColor Red
}

Write-Host "`n=========================================" -ForegroundColor Green
Write-Host "[OK] FRONTEND RECONSTRUIDO" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "PROBAR EN NAVEGADOR:" -ForegroundColor Cyan
Write-Host "  http://localhost/app" -ForegroundColor White
Write-Host ""
Write-Host "[IMPORTANTE] Si ves pantalla blanca:" -ForegroundColor Yellow
Write-Host "  1. Presiona CTRL+SHIFT+R (hard refresh)" -ForegroundColor White
Write-Host "  2. O abre en modo incognito" -ForegroundColor White
Write-Host "  3. Abre DevTools (F12) y revisa errores en Console" -ForegroundColor White
Write-Host ""

