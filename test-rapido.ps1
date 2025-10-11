# =====================================================
# TEST RAPIDO - Solo backend con BCrypt fix
# =====================================================

Write-Host "=== TEST RAPIDO - BCrypt Fix ===" -ForegroundColor Cyan
Write-Host ""

cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro

Write-Host "PASO 1: Deteniendo..." -ForegroundColor Yellow
docker compose down -v 2>$null

Write-Host "`nPASO 2: Rebuild backend (3-5 min)..." -ForegroundColor Yellow
docker compose build --no-cache vetcare-backend

if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Build fallo" -ForegroundColor Red
    exit 1
}

Write-Host "`nPASO 3: Levantando backend..." -ForegroundColor Yellow
docker compose up -d vetcare-backend

Write-Host "Esperando 70 segundos..." -ForegroundColor Gray
Start-Sleep -Seconds 70

Write-Host "`nPASO 4: Verificando logs..." -ForegroundColor Yellow
docker compose logs vetcare-backend --tail=40 | Select-String "Usuario.*creado|BCrypt|Started|Error|Exception"

Write-Host "`nPASO 5: Probando health..." -ForegroundColor Yellow
try {
    $health = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 5 -UseBasicParsing
    Write-Host "[OK] Backend UP (Status: $($health.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Backend no responde" -ForegroundColor Red
    docker compose logs vetcare-backend --tail=20
    exit 1
}

Write-Host "`nPASO 6: Probando login ADMIN..." -ForegroundColor Yellow
$body = @{
    email = "admin@clinicaveterinaria.com"
    password = "admin123"
} | ConvertTo-Json

try {
    $login = Invoke-RestMethod -Uri "http://localhost:8080/api/auth/login" -Method POST -Body $body -ContentType "application/json"

    if ($login.token) {
        Write-Host "[EXITO] Login funcionando!" -ForegroundColor Green
        Write-Host "Token: $($login.token.Substring(0,30))..." -ForegroundColor Gray
        Write-Host "Usuario: $($login.nombre)" -ForegroundColor Gray
        Write-Host "Rol: $($login.rol)" -ForegroundColor Gray
    }
} catch {
    Write-Host "[ERROR] Login fallo:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    docker compose logs vetcare-backend --tail=15 | Select-String "login|BCrypt|password"
    exit 1
}

Write-Host "`n=========================================" -ForegroundColor Green
Write-Host "BACKEND FUNCIONANDO CORRECTAMENTE" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Siguiente paso: Levantar frontend y landing" -ForegroundColor Cyan
Write-Host "Comando: docker compose up -d" -ForegroundColor White
Write-Host ""

