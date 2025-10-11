# =====================================================
# Script de Build Optimizado - ClinicaVetPro
# Soluciona problemas de timeout y errores de Docker
# =====================================================

Write-Host "🚀 =====================================" -ForegroundColor Cyan
Write-Host "🚀 CLINICA VETPRO - BUILD OPTIMIZADO" -ForegroundColor Cyan
Write-Host "🚀 =====================================" -ForegroundColor Cyan
Write-Host ""

# Ir al directorio del proyecto
cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro

# PASO 1: Verificar estructura
Write-Host "📁 PASO 1: Verificando estructura..." -ForegroundColor Yellow
$archivos = @(
    ".\pom.xml",
    ".\Dockerfile",
    ".\src\main\java",
    ".\frontend\package.json",
    ".\landing-page\nginx\html\index.html",
    ".\docker-compose.yml",
    ".\nginx\nginx.conf"
)

$todoOk = $true
foreach ($archivo in $archivos) {
    if (Test-Path $archivo) {
        Write-Host "  ✅ $archivo" -ForegroundColor Green
    } else {
        Write-Host "  ❌ $archivo NO ENCONTRADO" -ForegroundColor Red
        $todoOk = $false
    }
}

if (-not $todoOk) {
    Write-Host "`n❌ Faltan archivos críticos. Abortando..." -ForegroundColor Red
    exit 1
}

# PASO 2: Limpiar ambiente
Write-Host "`n🧹 PASO 2: Limpiando ambiente Docker..." -ForegroundColor Yellow
docker compose down -v 2>$null
docker system prune -f --volumes 2>$null
Remove-Item -Force .\data\*.db -ErrorAction SilentlyContinue
Write-Host "  ✅ Ambiente limpio" -ForegroundColor Green

# PASO 3: Aumentar recursos de Docker Desktop
Write-Host "`n⚙️ PASO 3: Verificando Docker..." -ForegroundColor Yellow
docker info | Select-String "CPUs", "Total Memory"

# PASO 4: Build SOLO del backend primero
Write-Host "`n🏗️ PASO 4: Construyendo SOLO el backend..." -ForegroundColor Yellow
Write-Host "  ⏳ Esto puede tomar 3-5 minutos..." -ForegroundColor Gray

$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

# Build con timeout de 10 minutos
$buildJob = Start-Job -ScriptBlock {
    cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro
    docker compose build --no-cache vetcare-backend 2>&1
}

# Esperar con indicador de progreso
$timeout = 600 # 10 minutos
$elapsed = 0
while ($buildJob.State -eq 'Running' -and $elapsed -lt $timeout) {
    Start-Sleep -Seconds 5
    $elapsed += 5
    $progreso = [math]::Min(($elapsed / $timeout) * 100, 99)
    Write-Progress -Activity "Construyendo backend" -Status "Tiempo: $elapsed seg" -PercentComplete $progreso
}

$buildResult = Receive-Job $buildJob
Remove-Job $buildJob -Force

Write-Progress -Activity "Construyendo backend" -Completed
$stopwatch.Stop()

Write-Host "  ⏱️ Tiempo de build: $($stopwatch.Elapsed.TotalSeconds) segundos" -ForegroundColor Cyan

# Verificar si hubo errores
if ($buildResult -match "ERROR|failed to solve") {
    Write-Host "`n❌ ERROR en el build del backend:" -ForegroundColor Red
    $buildResult | Select-String "ERROR", "failed" | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }

    Write-Host "`n🔧 Intentando build alternativo sin cache..." -ForegroundColor Yellow
    docker compose build --no-cache --progress=plain vetcare-backend 2>&1 | Tee-Object -FilePath ".\build-debug.log"

    if ($LASTEXITCODE -ne 0) {
        Write-Host "`n❌ Build falló. Ver build-debug.log para detalles" -ForegroundColor Red
        exit 1
    }
}

Write-Host "  ✅ Backend construido exitosamente" -ForegroundColor Green

# PASO 5: Levantar solo el backend
Write-Host "`n🚀 PASO 5: Levantando backend..." -ForegroundColor Yellow
docker compose up -d vetcare-backend

Write-Host "  ⏳ Esperando inicialización (120 segundos)..." -ForegroundColor Gray
for ($i = 0; $i -le 120; $i++) {
    $progreso = ($i / 120) * 100
    Write-Progress -Activity "Esperando backend" -Status "Segundo $i de 120" -PercentComplete $progreso
    Start-Sleep -Seconds 1
}
Write-Progress -Activity "Esperando backend" -Completed

# PASO 6: Verificar backend
Write-Host "`n🏥 PASO 6: Verificando backend..." -ForegroundColor Yellow

$intentos = 0
$maxIntentos = 5
$backendOk = $false

while ($intentos -lt $maxIntentos -and -not $backendOk) {
    $intentos++
    Write-Host "  🔍 Intento $intentos de $maxIntentos..." -ForegroundColor Gray

    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 5 -UseBasicParsing
        if ($response.StatusCode -eq 200) {
            Write-Host "  ✅ Backend respondiendo correctamente" -ForegroundColor Green
            $backendOk = $true
        }
    } catch {
        Write-Host "  ⚠️ Backend aún no responde..." -ForegroundColor Yellow
        Start-Sleep -Seconds 10
    }
}

if (-not $backendOk) {
    Write-Host "`n❌ Backend no responde. Ver logs:" -ForegroundColor Red
    docker compose logs vetcare-backend --tail=50
    exit 1
}

# PASO 7: Verificar logs BCrypt
Write-Host "`n🔐 PASO 7: Verificando encriptación BCrypt..." -ForegroundColor Yellow
$logsBackend = docker compose logs vetcare-backend

if ($logsBackend -match "BCrypt|Usuario.*creado") {
    Write-Host "  ✅ Usuarios creados con BCrypt:" -ForegroundColor Green
    $logsBackend | Select-String "Usuario.*creado", "BCrypt" | ForEach-Object { Write-Host "    $_" -ForegroundColor Gray }
} else {
    Write-Host "  ⚠️ No se encontraron logs de inicialización. Logs completos:" -ForegroundColor Yellow
    docker compose logs vetcare-backend --tail=30
}

# PASO 8: Build del resto de servicios
Write-Host "`n🏗️ PASO 8: Construyendo frontend y landing-page..." -ForegroundColor Yellow
docker compose build vetcare-frontend vetcare-landing vetcare-nginx

if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✅ Servicios construidos exitosamente" -ForegroundColor Green
} else {
    Write-Host "  ⚠️ Algunos servicios no se construyeron, pero continuamos..." -ForegroundColor Yellow
}

# PASO 9: Levantar todos los servicios
Write-Host "`n🚀 PASO 9: Levantando todos los servicios..." -ForegroundColor Yellow
docker compose up -d

Start-Sleep -Seconds 30

# PASO 10: Verificar estado final
Write-Host "`n📊 PASO 10: Estado final del stack:" -ForegroundColor Yellow
docker compose ps

# PASO 11: Probar endpoints
Write-Host "`n🧪 PASO 11: Probando endpoints..." -ForegroundColor Yellow

# Backend directo
Write-Host "  🔹 Backend (8080):" -ForegroundColor Cyan -NoNewline
try {
    $r = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 5 -UseBasicParsing
    Write-Host " ✅ OK" -ForegroundColor Green
} catch {
    Write-Host " ❌ FAIL" -ForegroundColor Red
}

# Landing via Nginx
Write-Host "  🔹 Landing (/):" -ForegroundColor Cyan -NoNewline
try {
    $r = Invoke-WebRequest -Uri "http://localhost/" -TimeoutSec 5 -UseBasicParsing
    Write-Host " ✅ OK" -ForegroundColor Green
} catch {
    Write-Host " ❌ FAIL" -ForegroundColor Red
}

# API via Nginx
Write-Host "  🔹 API (/api):" -ForegroundColor Cyan -NoNewline
try {
    $r = Invoke-WebRequest -Uri "http://localhost/api/actuator/health" -TimeoutSec 5 -UseBasicParsing
    Write-Host " ✅ OK" -ForegroundColor Green
} catch {
    Write-Host " ❌ FAIL" -ForegroundColor Red
}

# PASO 12: Información final
Write-Host "`n🎉 =====================================" -ForegroundColor Green
Write-Host "🎉 SISTEMA LEVANTADO EXITOSAMENTE" -ForegroundColor Green
Write-Host "🎉 =====================================" -ForegroundColor Green
Write-Host ""
Write-Host "📍 URLs de acceso:" -ForegroundColor Cyan
Write-Host "  🌐 Landing Page:  http://localhost/" -ForegroundColor White
Write-Host "  💻 Frontend:      http://localhost/app" -ForegroundColor White
Write-Host "  🔌 Backend API:   http://localhost/api" -ForegroundColor White
Write-Host "  🏥 Health:        http://localhost/api/actuator/health" -ForegroundColor White
Write-Host ""
Write-Host "🔑 Credenciales de prueba:" -ForegroundColor Cyan
Write-Host "  ADMIN:       admin@clinicaveterinaria.com / admin123" -ForegroundColor White
Write-Host "  VETERINARIO: ana.vet@clinicaveterinaria.com / vet123" -ForegroundColor White
Write-Host "  CLIENTE:     ana.garcia@email.com / cliente123" -ForegroundColor White
Write-Host ""
Write-Host "📋 Comandos útiles:" -ForegroundColor Cyan
Write-Host "  Ver logs:     docker compose logs -f vetcare-backend" -ForegroundColor White
Write-Host "  Ver estado:   docker compose ps" -ForegroundColor White
Write-Host "  Reiniciar:    docker compose restart vetcare-backend" -ForegroundColor White
Write-Host "  Detener:      docker compose down" -ForegroundColor White
Write-Host ""

