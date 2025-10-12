# =====================================================
# Reiniciar solo Nginx (10 segundos)
# =====================================================

Write-Host "`n[REINICIAR NGINX] Aplicando nueva configuracion..." -ForegroundColor Cyan
Write-Host "================================================`n" -ForegroundColor Cyan

cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro

Write-Host "[PASO 1] Deteniendo Nginx..." -ForegroundColor Yellow
docker compose stop vetcare-nginx
docker compose rm -f vetcare-nginx
Write-Host "  [OK] Nginx detenido`n" -ForegroundColor Green

Write-Host "[PASO 2] Levantando Nginx con nueva config..." -ForegroundColor Yellow
docker compose up -d vetcare-nginx
Start-Sleep -Seconds 5
Write-Host "  [OK] Nginx reiniciado`n" -ForegroundColor Green

Write-Host "[PASO 3] Verificando rutas..." -ForegroundColor Yellow

Write-Host "  1. Landing (/) : " -ForegroundColor Cyan -NoNewline
try {
    $r = Invoke-WebRequest -Uri "http://localhost/" -TimeoutSec 3 -UseBasicParsing
    Write-Host "[OK] ($($r.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "[ERROR]" -ForegroundColor Red
}

Write-Host "  2. API Health (/api/actuator/health) : " -ForegroundColor Cyan -NoNewline
try {
    $r = Invoke-WebRequest -Uri "http://localhost/api/actuator/health" -TimeoutSec 3 -UseBasicParsing
    Write-Host "[OK] ($($r.StatusCode))" -ForegroundColor Green
    Write-Host "     Respuesta: $($r.Content)" -ForegroundColor Gray
} catch {
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "  3. Frontend (/app) : " -ForegroundColor Cyan -NoNewline
try {
    $r = Invoke-WebRequest -Uri "http://localhost/app" -TimeoutSec 3 -UseBasicParsing
    Write-Host "[OK] ($($r.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "[ERROR]" -ForegroundColor Red
}

Write-Host "`n[PASO 4] Estado de servicios:" -ForegroundColor Yellow
docker compose ps

Write-Host "`n=========================================" -ForegroundColor Green
Write-Host "[OK] NGINX REINICIADO" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Probar en navegador:" -ForegroundColor Cyan
Write-Host "  http://localhost/api/actuator/health" -ForegroundColor White
Write-Host "  http://localhost/app" -ForegroundColor White
Write-Host ""

