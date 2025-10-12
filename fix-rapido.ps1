# =====================================================
# FIX RAPIDO - Solo reconstruir backend (1-2 minutos)
# =====================================================

Write-Host "`n[FIX RAPIDO] Reconstruyendo solo backend" -ForegroundColor Cyan
Write-Host "============================================`n" -ForegroundColor Cyan

cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro

# PASO 1: Detener solo el backend
Write-Host "[PASO 1] Deteniendo backend..." -ForegroundColor Yellow
docker compose stop vetcare-backend
docker compose rm -f vetcare-backend
Write-Host "  [OK] Backend detenido`n" -ForegroundColor Green

# PASO 2: Reconstruir backend
Write-Host "[PASO 2] Reconstruyendo backend (1-2 minutos)..." -ForegroundColor Yellow
docker compose build --no-cache vetcare-backend

if ($LASTEXITCODE -ne 0) {
    Write-Host "  [ERROR] Error en build" -ForegroundColor Red
    exit 1
}
Write-Host "  [OK] Backend reconstruido`n" -ForegroundColor Green

# PASO 3: Levantar backend
Write-Host "[PASO 3] Levantando backend..." -ForegroundColor Yellow
docker compose up -d vetcare-backend
Write-Host "  Esperando 60 segundos (el backend tarda en iniciar)..." -ForegroundColor Gray
Start-Sleep -Seconds 60

# PASO 4: Verificar backend
Write-Host "`n[PASO 4] Verificando backend..." -ForegroundColor Yellow

$intentos = 0
$maxIntentos = 10
$backendOk = $false

while ($intentos -lt $maxIntentos -and -not $backendOk) {
    $intentos++
    Write-Host "  Intento $intentos/$maxIntentos..." -ForegroundColor Gray

    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 5 -UseBasicParsing
        if ($response.StatusCode -eq 200) {
            Write-Host "  [OK] Backend funcionando (Status: $($response.StatusCode))`n" -ForegroundColor Green
            $backendOk = $true
        }
    } catch {
        if ($intentos -lt $maxIntentos) {
            Start-Sleep -Seconds 15
        }
    }
}

if (-not $backendOk) {
    Write-Host "  [ERROR] Backend no responde. Ver logs:`n" -ForegroundColor Red
    docker compose logs vetcare-backend --tail=30
    exit 1
}

# PASO 5: Verificar rutas publicas
Write-Host "[PASO 5] Probando rutas publicas..." -ForegroundColor Yellow

Write-Host "  /actuator/health (directo): " -ForegroundColor Cyan -NoNewline
try {
    $r = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 3 -UseBasicParsing
    Write-Host "[OK] ($($r.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "[ERROR]" -ForegroundColor Red
}

Write-Host "  /api/actuator/health (via Nginx): " -ForegroundColor Cyan -NoNewline
try {
    $r = Invoke-WebRequest -Uri "http://localhost/api/actuator/health" -TimeoutSec 3 -UseBasicParsing
    Write-Host "[OK] ($($r.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] - $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "`n  [INFO] Si falla, reinicia nginx: docker compose restart vetcare-nginx" -ForegroundColor Yellow
}

# PASO 6: Probar login
Write-Host "`n[PASO 6] Probando login ADMIN..." -ForegroundColor Yellow

$loginBody = @{
    email = "admin@clinicaveterinaria.com"
    password = "admin123"
} | ConvertTo-Json

try {
    $loginResponse = Invoke-RestMethod -Uri "http://localhost:8080/api/auth/login" `
        -Method Post `
        -ContentType "application/json" `
        -Body $loginBody `
        -TimeoutSec 5

    Write-Host "  [OK] Login exitoso!" -ForegroundColor Green
    Write-Host "  Token generado" -ForegroundColor Gray
    Write-Host "  Rol: $($loginResponse.rol)`n" -ForegroundColor Gray
} catch {
    Write-Host "  [ERROR] Login fallo: $($_.Exception.Message)`n" -ForegroundColor Red
}

# PASO 7: Estado final
Write-Host "[PASO 7] Estado de servicios..." -ForegroundColor Yellow
docker compose ps
Write-Host ""

# RESUMEN FINAL
Write-Host "=========================================" -ForegroundColor Green
Write-Host "[OK] BACKEND ACTUALIZADO CORRECTAMENTE" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "PROBAR AHORA:" -ForegroundColor Cyan
Write-Host "  1. http://localhost/api/actuator/health" -ForegroundColor White
Write-Host "  2. http://localhost/app (debe cargar React)" -ForegroundColor White
Write-Host "  3. Login con admin@clinicaveterinaria.com / admin123" -ForegroundColor White
Write-Host ""
Write-Host "[AVISO] SI /app SIGUE MOSTRANDO LANDING:" -ForegroundColor Yellow
Write-Host "  - Presiona CTRL+SHIFT+R en el navegador" -ForegroundColor White
Write-Host "  - O abre en modo incognito (CTRL+SHIFT+N)" -ForegroundColor White
Write-Host ""
Write-Host "Si persisten problemas:" -ForegroundColor Cyan
Write-Host "  docker compose restart vetcare-nginx" -ForegroundColor White
Write-Host "  docker compose logs vetcare-nginx --tail=20" -ForegroundColor White
Write-Host ""

