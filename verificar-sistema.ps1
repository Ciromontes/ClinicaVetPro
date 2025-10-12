# =====================================================
# VERIFICACION Y CORRECCION FINAL
# =====================================================

Write-Host "=== VERIFICACION DEL SISTEMA ===" -ForegroundColor Cyan
Write-Host ""

cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro

# PASO 1: Ver estado actual
Write-Host "PASO 1: Estado actual de servicios" -ForegroundColor Yellow
docker compose ps
Write-Host ""

# PASO 2: Ver logs de servicios unhealthy
Write-Host "PASO 2: Verificando por que frontend/landing estan unhealthy..." -ForegroundColor Yellow
Write-Host ""
Write-Host "Logs del frontend:" -ForegroundColor Cyan
docker compose logs vetcare-frontend --tail=15
Write-Host ""
Write-Host "Logs de la landing:" -ForegroundColor Cyan
docker compose logs vetcare-landing --tail=15
Write-Host ""

# PASO 3: Verificar si nginx está corriendo
Write-Host "PASO 3: Verificando nginx..." -ForegroundColor Yellow
$nginxRunning = docker compose ps | Select-String "vetcare-nginx"
if ($nginxRunning) {
    Write-Host "  [OK] Nginx encontrado" -ForegroundColor Green
} else {
    Write-Host "  [AVISO] Nginx no está corriendo" -ForegroundColor Yellow
    Write-Host "  Levantando nginx..." -ForegroundColor Cyan
    docker compose up -d vetcare-nginx
    Start-Sleep -Seconds 5
}

# PASO 4: Levantar TODOS los servicios (por si acaso)
Write-Host "`nPASO 4: Asegurando que TODOS los servicios esten UP..." -ForegroundColor Yellow
docker compose up -d
Start-Sleep -Seconds 10

# PASO 5: Estado final
Write-Host "`nPASO 5: Estado final de servicios" -ForegroundColor Yellow
docker compose ps
Write-Host ""

# PASO 6: Probar endpoints directamente
Write-Host "PASO 6: Probando endpoints..." -ForegroundColor Yellow
Write-Host ""

# Backend directo
Write-Host "  Backend (8080): " -ForegroundColor Cyan -NoNewline
try {
    $backend = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 3 -UseBasicParsing
    Write-Host "OK ($($backend.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "FAIL - $($_.Exception.Message)" -ForegroundColor Red
}

# Landing via Nginx
Write-Host "  Landing (/): " -ForegroundColor Cyan -NoNewline
try {
    $landing = Invoke-WebRequest -Uri "http://localhost/" -TimeoutSec 3 -UseBasicParsing
    Write-Host "OK ($($landing.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "FAIL - $($_.Exception.Message)" -ForegroundColor Red
}

# Frontend via Nginx
Write-Host "  Frontend (/app): " -ForegroundColor Cyan -NoNewline
try {
    $frontend = Invoke-WebRequest -Uri "http://localhost/app" -TimeoutSec 3 -UseBasicParsing
    Write-Host "OK ($($frontend.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "FAIL - $($_.Exception.Message)" -ForegroundColor Red
}

# API via Nginx
Write-Host "  API (/api): " -ForegroundColor Cyan -NoNewline
try {
    $api = Invoke-WebRequest -Uri "http://localhost/api/actuator/health" -TimeoutSec 3 -UseBasicParsing
    Write-Host "OK ($($api.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "FAIL - $($_.Exception.Message)" -ForegroundColor Red
}

# PASO 7: Probar login
Write-Host "`nPASO 7: Probando login ADMIN..." -ForegroundColor Yellow
$body = @{
    email = "admin@clinicaveterinaria.com"
    password = "admin123"
} | ConvertTo-Json

Write-Host "  Login directo (8080): " -ForegroundColor Cyan -NoNewline
try {
    $loginDirect = Invoke-RestMethod -Uri "http://localhost:8080/api/auth/login" -Method POST -Body $body -ContentType "application/json"
    if ($loginDirect.token) {
        Write-Host "OK - Token generado" -ForegroundColor Green
        Write-Host "    Usuario: $($loginDirect.nombre)" -ForegroundColor Gray
        Write-Host "    Rol: $($loginDirect.rol)" -ForegroundColor Gray
        Write-Host "    Token: $($loginDirect.token.Substring(0,30))..." -ForegroundColor Gray
    }
} catch {
    Write-Host "FAIL - $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n  Login via Nginx (/api): " -ForegroundColor Cyan -NoNewline
try {
    $loginNginx = Invoke-RestMethod -Uri "http://localhost/api/auth/login" -Method POST -Body $body -ContentType "application/json"
    if ($loginNginx.token) {
        Write-Host "OK - Token generado" -ForegroundColor Green
    }
} catch {
    Write-Host "FAIL (pero OK si login directo funciona)" -ForegroundColor Yellow
}

# PASO 8: Instrucciones para el navegador
Write-Host "`n=========================================" -ForegroundColor Green
Write-Host "VERIFICACION COMPLETADA" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "AHORA PRUEBA EN EL NAVEGADOR:" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Abre: http://localhost/" -ForegroundColor White
Write-Host "   Debes ver: Landing page de la clinica" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Abre: http://localhost/app" -ForegroundColor White
Write-Host "   Debes ver: Formulario de login del frontend React" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Abre: http://localhost/api/actuator/health" -ForegroundColor White
Write-Host '   Debes ver: {"status":"UP"}' -ForegroundColor Gray
Write-Host ""
Write-Host "POSTMAN - PRUEBA LOGIN:" -ForegroundColor Cyan
Write-Host "  POST http://localhost:8080/api/auth/login" -ForegroundColor White
Write-Host "  Body (JSON):" -ForegroundColor Gray
Write-Host '  {' -ForegroundColor Gray
Write-Host '    "email": "admin@clinicaveterinaria.com",' -ForegroundColor Gray
Write-Host '    "password": "admin123"' -ForegroundColor Gray
Write-Host '  }' -ForegroundColor Gray
Write-Host ""
Write-Host "SI TODO FUNCIONA EN EL NAVEGADOR:" -ForegroundColor Yellow
Write-Host "  Ejecuta: .\capturas-melisa.ps1" -ForegroundColor White
Write-Host "  (Para tomar las capturas del video)" -ForegroundColor Gray
Write-Host ""

