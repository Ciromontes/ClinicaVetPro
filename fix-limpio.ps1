# =====================================================
# FIX URGENTE - Eliminar archivo problematico y rebuild
# =====================================================

Write-Host "=== FIX URGENTE - ClinicaVetPro ===" -ForegroundColor Cyan
Write-Host ""

cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro

# PASO 1: Eliminar archivo problematico
Write-Host "PASO 1: Eliminando application-docker.properties problematico..." -ForegroundColor Yellow
$archivo = ".\src\main\resources\application-docker.properties"
if (Test-Path $archivo) {
    Remove-Item $archivo -Force
    Write-Host "  [OK] Archivo eliminado" -ForegroundColor Green
} else {
    Write-Host "  [INFO] Archivo ya no existe" -ForegroundColor Gray
}

# PASO 2: Verificar que application.properties existe
Write-Host "`nPASO 2: Verificando application.properties..." -ForegroundColor Yellow
if (Test-Path ".\src\main\resources\application.properties") {
    Write-Host "  [OK] application.properties encontrado" -ForegroundColor Green
} else {
    Write-Host "  [ERROR] application.properties no encontrado" -ForegroundColor Red
    exit 1
}

# PASO 3: Limpiar Docker
Write-Host "`nPASO 3: Limpiando Docker..." -ForegroundColor Yellow
docker compose down -v 2>$null
docker system prune -f 2>$null
Write-Host "  [OK] Docker limpio" -ForegroundColor Green

# PASO 4: Verificar estructura
Write-Host "`nPASO 4: Verificando estructura..." -ForegroundColor Yellow
$archivos = @(
    ".\pom.xml",
    ".\Dockerfile",
    ".\src\main\java",
    ".\frontend\package.json",
    ".\landing-page\nginx\html\index.html",
    ".\docker-compose.yml"
)

$todoOk = $true
foreach ($archivo in $archivos) {
    if (Test-Path $archivo) {
        Write-Host "  [OK] $archivo" -ForegroundColor Green
    } else {
        Write-Host "  [FALTA] $archivo NO ENCONTRADO" -ForegroundColor Red
        $todoOk = $false
    }
}

if (-not $todoOk) {
    Write-Host "`n[ERROR] Faltan archivos criticos. Abortando..." -ForegroundColor Red
    exit 1
}

# PASO 5: Rebuild backend
Write-Host "`nPASO 5: Reconstruyendo backend (sin cache)..." -ForegroundColor Yellow
Write-Host "  Esto tomara 3-5 minutos..." -ForegroundColor Gray

docker compose build --no-cache vetcare-backend 2>&1 | Tee-Object -FilePath ".\fix-build.log"

if ($LASTEXITCODE -eq 0) {
    Write-Host "  [OK] Backend construido exitosamente" -ForegroundColor Green
} else {
    Write-Host "  [ERROR] Error en build. Ver fix-build.log" -ForegroundColor Red
    Get-Content ".\fix-build.log" | Select-String "ERROR" | Select-Object -Last 10
    exit 1
}

# PASO 6: Levantar backend
Write-Host "`nPASO 6: Levantando backend..." -ForegroundColor Yellow
docker compose up -d vetcare-backend

Write-Host "  Esperando 90 segundos..." -ForegroundColor Gray
Start-Sleep -Seconds 90

# PASO 7: Verificar backend
Write-Host "`nPASO 7: Verificando backend..." -ForegroundColor Yellow

$intentos = 0
$backendOk = $false

while ($intentos -lt 3 -and -not $backendOk) {
    $intentos++
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 5 -UseBasicParsing
        if ($response.StatusCode -eq 200) {
            Write-Host "  [OK] Backend respondiendo" -ForegroundColor Green
            $backendOk = $true
        }
    } catch {
        Write-Host "  Intento $intentos/3..." -ForegroundColor Gray
        Start-Sleep -Seconds 10
    }
}

if (-not $backendOk) {
    Write-Host "  [ERROR] Backend no responde. Logs:" -ForegroundColor Red
    docker compose logs vetcare-backend --tail=30
    exit 1
}

# PASO 8: Verificar usuarios BCrypt
Write-Host "`nPASO 8: Verificando usuarios BCrypt..." -ForegroundColor Yellow
$logs = docker compose logs vetcare-backend
if ($logs -match "Usuario.*creado|BCrypt") {
    Write-Host "  [OK] Usuarios creados correctamente" -ForegroundColor Green
    $logs | Select-String "Usuario.*creado" | ForEach-Object { Write-Host "    $_" -ForegroundColor Gray }
} else {
    Write-Host "  [AVISO] No se encontraron logs de usuarios" -ForegroundColor Yellow
}

# PASO 9: Build otros servicios
Write-Host "`nPASO 9: Construyendo frontend y landing..." -ForegroundColor Yellow
docker compose build vetcare-frontend vetcare-landing vetcare-nginx

# PASO 10: Levantar todo
Write-Host "`nPASO 10: Levantando todos los servicios..." -ForegroundColor Yellow
docker compose up -d

Start-Sleep -Seconds 20

# PASO 11: Estado final
Write-Host "`nESTADO FINAL:" -ForegroundColor Yellow
docker compose ps

# PASO 12: Probar endpoints
Write-Host "`nPRUEBAS:" -ForegroundColor Yellow

Write-Host "  Backend (8080):" -ForegroundColor Cyan -NoNewline
try {
    Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 3 -UseBasicParsing | Out-Null
    Write-Host " OK" -ForegroundColor Green
} catch { Write-Host " FAIL" -ForegroundColor Red }

Write-Host "  Landing (/):" -ForegroundColor Cyan -NoNewline
try {
    Invoke-WebRequest -Uri "http://localhost/" -TimeoutSec 3 -UseBasicParsing | Out-Null
    Write-Host " OK" -ForegroundColor Green
} catch { Write-Host " FAIL" -ForegroundColor Red }

Write-Host "  Frontend (/app):" -ForegroundColor Cyan -NoNewline
try {
    Invoke-WebRequest -Uri "http://localhost/app" -TimeoutSec 3 -UseBasicParsing | Out-Null
    Write-Host " OK" -ForegroundColor Green
} catch { Write-Host " FAIL" -ForegroundColor Red }

Write-Host "  API (/api):" -ForegroundColor Cyan -NoNewline
try {
    Invoke-WebRequest -Uri "http://localhost/api/actuator/health" -TimeoutSec 3 -UseBasicParsing | Out-Null
    Write-Host " OK" -ForegroundColor Green
} catch { Write-Host " FAIL" -ForegroundColor Red }

# PASO 13: Info final
Write-Host "`n=========================================" -ForegroundColor Green
Write-Host "FIX COMPLETADO" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "URLs:" -ForegroundColor Cyan
Write-Host "  Landing:  http://localhost/" -ForegroundColor White
Write-Host "  Frontend: http://localhost/app" -ForegroundColor White
Write-Host "  API:      http://localhost/api" -ForegroundColor White
Write-Host "  Health:   http://localhost/api/actuator/health" -ForegroundColor White
Write-Host ""
Write-Host "Login ADMIN:" -ForegroundColor Cyan
Write-Host "  Email:    admin@clinicaveterinaria.com" -ForegroundColor White
Write-Host "  Password: admin123" -ForegroundColor White
Write-Host ""
Write-Host "Ver logs: docker compose logs -f vetcare-backend" -ForegroundColor Gray
Write-Host ""

