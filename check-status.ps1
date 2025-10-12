# Verificar estado actual del backend

Write-Host "`n[CHECK] Verificando estado del backend..." -ForegroundColor Cyan

Write-Host "`n1. Estado del contenedor:" -ForegroundColor Yellow
docker compose ps vetcare-backend

Write-Host "`n2. Ultimos logs (20 lineas):" -ForegroundColor Yellow
docker compose logs vetcare-backend --tail=20

Write-Host "`n3. Probando health endpoint:" -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 5 -UseBasicParsing
    Write-Host "  [OK] Backend respondiendo: $($response.StatusCode)" -ForegroundColor Green
    Write-Host "  Contenido: $($response.Content)" -ForegroundColor Gray
} catch {
    Write-Host "  [ERROR] Backend no responde: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n4. Probando via Nginx:" -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost/api/actuator/health" -TimeoutSec 5 -UseBasicParsing
    Write-Host "  [OK] Nginx -> Backend: $($response.StatusCode)" -ForegroundColor Green
} catch {
    Write-Host "  [ERROR] Nginx no responde: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""

