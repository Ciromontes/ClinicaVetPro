# =====================================================
# SCRIPT PARA MELISA - Inicio Rápido ClinicaVetPro
# Ejecutar DESPUÉS de clonar los 3 repositorios
# =====================================================

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "CLINICAVETPRO - INICIO RAPIDO PARA MELISA" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# PASO 1: Verificar Docker Desktop
Write-Host "PASO 1: Verificando Docker Desktop..." -ForegroundColor Yellow
try {
    docker --version | Out-Null
    Write-Host "  [OK] Docker instalado" -ForegroundColor Green
} catch {
    Write-Host "  [ERROR] Docker no encontrado. Abre Docker Desktop primero" -ForegroundColor Red
    Write-Host "  Presiona Enter después de abrir Docker Desktop..." -ForegroundColor Yellow
    Read-Host
}

# Verificar que Docker esté corriendo
try {
    docker ps | Out-Null
    Write-Host "  [OK] Docker corriendo" -ForegroundColor Green
} catch {
    Write-Host "  [ERROR] Docker no está corriendo" -ForegroundColor Red
    Write-Host "  Abre Docker Desktop y espera a que inicie" -ForegroundColor Yellow
    exit 1
}

# PASO 2: Verificar estructura de carpetas
Write-Host "`nPASO 2: Verificando estructura de repositorios..." -ForegroundColor Yellow

$directorioActual = Get-Location
Write-Host "  Directorio actual: $directorioActual" -ForegroundColor Gray

$archivosRequeridos = @{
    "Backend pom.xml" = ".\pom.xml"
    "Backend Dockerfile" = ".\Dockerfile"
    "Backend docker-compose" = ".\docker-compose.yml"
    "Frontend package.json" = "..\frontend\package.json"
    "Frontend Dockerfile" = "..\frontend\Dockerfile"
    "Landing Dockerfile" = "..\landing-page\Dockerfile"
}

$todoOk = $true
foreach ($nombre in $archivosRequeridos.Keys) {
    $ruta = $archivosRequeridos[$nombre]
    if (Test-Path $ruta) {
        Write-Host "  [OK] $nombre" -ForegroundColor Green
    } else {
        Write-Host "  [FALTA] $nombre en $ruta" -ForegroundColor Red
        $todoOk = $false
    }
}

if (-not $todoOk) {
    Write-Host "`n[ERROR] Estructura de carpetas incorrecta" -ForegroundColor Red
    Write-Host "Estructura esperada:" -ForegroundColor Yellow
    Write-Host "  C:\ClinicaVetPro\" -ForegroundColor White
    Write-Host "  ├── backend\" -ForegroundColor White
    Write-Host "  ├── frontend\" -ForegroundColor White
    Write-Host "  └── landing-page\" -ForegroundColor White
    Write-Host ""
    Write-Host "Lee INSTRUCCIONES_MELISA.md para más detalles" -ForegroundColor Yellow
    exit 1
}

# PASO 3: Limpiar ambiente anterior
Write-Host "`nPASO 3: Limpiando ambiente anterior..." -ForegroundColor Yellow
docker compose down -v 2>$null
Write-Host "  [OK] Ambiente limpio" -ForegroundColor Green

# PASO 4: Construir y levantar servicios
Write-Host "`nPASO 4: Construyendo y levantando servicios..." -ForegroundColor Yellow
Write-Host "  Esto tomara 5-8 minutos..." -ForegroundColor Gray
Write-Host "  Puedes ver el progreso en pantalla" -ForegroundColor Gray
Write-Host ""

$startTime = Get-Date
docker compose up -d --build

if ($LASTEXITCODE -ne 0) {
    Write-Host "`n[ERROR] Fallo al construir servicios" -ForegroundColor Red
    Write-Host "Ver logs arriba para detalles" -ForegroundColor Yellow
    exit 1
}

$buildTime = (Get-Date) - $startTime
Write-Host "`n  [OK] Servicios construidos en $([math]::Round($buildTime.TotalMinutes, 1)) minutos" -ForegroundColor Green

# PASO 5: Esperar inicialización
Write-Host "`nPASO 5: Esperando inicializacion (60 segundos)..." -ForegroundColor Yellow
Start-Sleep -Seconds 60

# PASO 6: Verificar servicios
Write-Host "`nPASO 6: Verificando servicios..." -ForegroundColor Yellow
docker compose ps

Write-Host "`nPASO 7: Probando endpoints..." -ForegroundColor Yellow

$endpoints = @{
    "Backend Health" = "http://localhost:8080/actuator/health"
    "Landing Page" = "http://localhost/"
    "Frontend App" = "http://localhost/app"
    "API via Nginx" = "http://localhost/api/actuator/health"
}

$todosOk = $true
foreach ($nombre in $endpoints.Keys) {
    $url = $endpoints[$nombre]
    Write-Host "  Probando $nombre..." -ForegroundColor Cyan -NoNewline
    try {
        $response = Invoke-WebRequest -Uri $url -TimeoutSec 5 -UseBasicParsing
        Write-Host " OK ($($response.StatusCode))" -ForegroundColor Green
    } catch {
        Write-Host " FAIL" -ForegroundColor Red
        $todosOk = $false
    }
}

# PASO 8: Probar login
Write-Host "`nPASO 8: Probando login de ADMIN..." -ForegroundColor Yellow
$body = @{
    email = "admin@clinicaveterinaria.com"
    password = "admin123"
} | ConvertTo-Json

try {
    $login = Invoke-RestMethod -Uri "http://localhost/api/auth/login" -Method POST -Body $body -ContentType "application/json"

    if ($login.token) {
        Write-Host "  [EXITO] Login funcionando correctamente" -ForegroundColor Green
        Write-Host "  Usuario: $($login.nombre)" -ForegroundColor Gray
        Write-Host "  Rol: $($login.rol)" -ForegroundColor Gray
        Write-Host "  Token generado: $($login.token.Substring(0,30))..." -ForegroundColor Gray
    }
} catch {
    Write-Host "  [ERROR] Login fallo" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
    $todosOk = $false
}

# RESULTADO FINAL
Write-Host "`n=========================================" -ForegroundColor Green
if ($todosOk) {
    Write-Host "SISTEMA LISTO PARA PRUEBAS" -ForegroundColor Green
} else {
    Write-Host "SISTEMA PARCIALMENTE FUNCIONAL" -ForegroundColor Yellow
}
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""

# INFORMACIÓN PARA MELISA
Write-Host "URLs PARA ABRIR EN EL NAVEGADOR:" -ForegroundColor Cyan
Write-Host "  Landing Page:  http://localhost/" -ForegroundColor White
Write-Host "  Frontend App:  http://localhost/app" -ForegroundColor White
Write-Host "  API Health:    http://localhost/api/actuator/health" -ForegroundColor White
Write-Host ""

Write-Host "CREDENCIALES PARA POSTMAN:" -ForegroundColor Cyan
Write-Host "  Email:    admin@clinicaveterinaria.com" -ForegroundColor White
Write-Host "  Password: admin123" -ForegroundColor White
Write-Host ""

Write-Host "COMANDOS PARA CAPTURAS:" -ForegroundColor Cyan
Write-Host "  1. Ver servicios UP:" -ForegroundColor Yellow
Write-Host "     docker compose ps" -ForegroundColor White
Write-Host ""
Write-Host "  2. Ver logs del backend:" -ForegroundColor Yellow
Write-Host "     docker compose logs vetcare-backend --tail=50" -ForegroundColor White
Write-Host ""
Write-Host "  3. Ver todos los logs:" -ForegroundColor Yellow
Write-Host "     docker compose logs --tail=30" -ForegroundColor White
Write-Host ""

Write-Host "POSTMAN - LOGIN EXITOSO:" -ForegroundColor Cyan
Write-Host "  POST http://localhost/api/auth/login" -ForegroundColor White
Write-Host "  Body (JSON):" -ForegroundColor Yellow
Write-Host '  {' -ForegroundColor White
Write-Host '    "email": "admin@clinicaveterinaria.com",' -ForegroundColor White
Write-Host '    "password": "admin123"' -ForegroundColor White
Write-Host '  }' -ForegroundColor White
Write-Host ""

Write-Host "PARA DETENER EL SISTEMA:" -ForegroundColor Cyan
Write-Host "  docker compose down" -ForegroundColor White
Write-Host ""

Write-Host "LEE EL ARCHIVO: INSTRUCCIONES_MELISA.md" -ForegroundColor Yellow
Write-Host "Para más detalles sobre las pruebas del video" -ForegroundColor Gray
Write-Host ""

Write-Host "BUENA SUERTE CON TU VIDEO, MELISA!" -ForegroundColor Green -BackgroundColor DarkGreen
Write-Host ""

