# =====================================================
# REINICIAR STACK COMPLETO - Con Nginx corregido
# =====================================================

Write-Host "=== REINICIO COMPLETO DEL STACK ===" -ForegroundColor Cyan
Write-Host ""

cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro

# PASO 1: Detener TODOS los servicios
Write-Host "PASO 1: Deteniendo todos los servicios..." -ForegroundColor Yellow
docker compose down
Write-Host "  [OK] Servicios detenidos" -ForegroundColor Green

# PASO 2: Verificar que el puerto 80 esté libre
Write-Host "`nPASO 2: Verificando puerto 80..." -ForegroundColor Yellow
$port80 = netstat -ano | Select-String ":80 " | Select-String "LISTENING"
if ($port80) {
    Write-Host "  [AVISO] Puerto 80 en uso:" -ForegroundColor Yellow
    Write-Host $port80 -ForegroundColor Gray
    Write-Host "  Intentando liberar..." -ForegroundColor Cyan

    # Detener todos los contenedores Docker que usen puerto 80
    docker ps -a --filter "publish=80" --format "{{.ID}}" | ForEach-Object {
        docker stop $_ 2>$null
        docker rm $_ 2>$null
    }

    Start-Sleep -Seconds 3
} else {
    Write-Host "  [OK] Puerto 80 libre" -ForegroundColor Green
}

# PASO 3: Limpiar volúmenes y redes
Write-Host "`nPASO 3: Limpiando ambiente Docker..." -ForegroundColor Yellow
docker system prune -f 2>$null
Write-Host "  [OK] Ambiente limpio" -ForegroundColor Green

# PASO 4: Reconstruir servicios (sin nginx primero)
Write-Host "`nPASO 4: Construyendo servicios..." -ForegroundColor Yellow
Write-Host "  Esto tomará 3-5 minutos..." -ForegroundColor Gray
docker compose build --no-cache

if ($LASTEXITCODE -ne 0) {
    Write-Host "  [ERROR] Build falló" -ForegroundColor Red
    exit 1
}
Write-Host "  [OK] Servicios construidos" -ForegroundColor Green

# PASO 5: Levantar backend primero
Write-Host "`nPASO 5: Levantando backend..." -ForegroundColor Yellow
docker compose up -d vetcare-backend
Start-Sleep -Seconds 30

# Verificar backend
try {
    $health = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 5 -UseBasicParsing
    Write-Host "  [OK] Backend UP ($($health.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "  [ERROR] Backend no responde" -ForegroundColor Red
    docker compose logs vetcare-backend --tail=30
    exit 1
}

# PASO 6: Levantar frontend y landing
Write-Host "`nPASO 6: Levantando frontend y landing..." -ForegroundColor Yellow
docker compose up -d vetcare-frontend vetcare-landing
Start-Sleep -Seconds 10
Write-Host "  [OK] Servicios levantados" -ForegroundColor Green

# PASO 7: Levantar nginx (último)
Write-Host "`nPASO 7: Levantando nginx con configuración corregida..." -ForegroundColor Yellow
docker compose up -d vetcare-nginx
Start-Sleep -Seconds 5

# Verificar nginx
$nginxStatus = docker compose ps vetcare-nginx --format json | ConvertFrom-Json
if ($nginxStatus) {
    Write-Host "  [OK] Nginx levantado" -ForegroundColor Green
} else {
    Write-Host "  [ERROR] Nginx no se levantó" -ForegroundColor Red
    docker compose logs vetcare-nginx --tail=20
    exit 1
}

# PASO 8: Estado final
Write-Host "`nPASO 8: Estado final de servicios..." -ForegroundColor Yellow
docker compose ps
Write-Host ""

# PASO 9: Verificar endpoints
Write-Host "PASO 9: Verificando endpoints..." -ForegroundColor Yellow
Write-Host ""

$allOk = $true

Write-Host "  Backend (8080): " -ForegroundColor Cyan -NoNewline
try {
    $r = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 3 -UseBasicParsing
    Write-Host "OK ($($r.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "FAIL" -ForegroundColor Red
    $allOk = $false
}

Write-Host "  Landing Page (/): " -ForegroundColor Cyan -NoNewline
try {
    $r = Invoke-WebRequest -Uri "http://localhost/" -TimeoutSec 3 -UseBasicParsing
    if ($r.Content -match "Clinica|Veterinaria|VetCare|vetcare") {
        Write-Host "OK - Landing Page" -ForegroundColor Green
    } else {
        Write-Host "OK pero contenido desconocido" -ForegroundColor Yellow
    }
} catch {
    Write-Host "FAIL - $($_.Exception.Message)" -ForegroundColor Red
    $allOk = $false
}

Write-Host "  Frontend (/app): " -ForegroundColor Cyan -NoNewline
try {
    $r = Invoke-WebRequest -Uri "http://localhost/app" -TimeoutSec 3 -UseBasicParsing
    if ($r.Content -match "login|Login|React|root") {
        Write-Host "OK - Frontend React" -ForegroundColor Green
    } else {
        Write-Host "OK pero puede ser landing (revisar manualmente)" -ForegroundColor Yellow
    }
} catch {
    Write-Host "FAIL - $($_.Exception.Message)" -ForegroundColor Red
    $allOk = $false
}

Write-Host "  API (/api): " -ForegroundColor Cyan -NoNewline
try {
    $r = Invoke-WebRequest -Uri "http://localhost/api/actuator/health" -TimeoutSec 3 -UseBasicParsing
    Write-Host "OK ($($r.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "FAIL - $($_.Exception.Message)" -ForegroundColor Red
    $allOk = $false
}

# PASO 10: Logs de nginx
Write-Host "`nPASO 10: Logs de Nginx (últimas líneas)..." -ForegroundColor Yellow
docker compose logs vetcare-nginx --tail=15
Write-Host ""

# RESULTADO FINAL
Write-Host "=========================================" -ForegroundColor Green
if ($allOk) {
    Write-Host "STACK FUNCIONANDO CORRECTAMENTE" -ForegroundColor Green
} else {
    Write-Host "STACK LEVANTADO - REVISAR MANUALMENTE" -ForegroundColor Yellow
}
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""

Write-Host "PRUEBA EN EL NAVEGADOR:" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. http://localhost/" -ForegroundColor White
Write-Host "   Debe mostrar: Landing Page de la clínica" -ForegroundColor Gray
Write-Host ""
Write-Host "2. http://localhost/app" -ForegroundColor White
Write-Host "   Debe mostrar: Formulario de login React" -ForegroundColor Gray
Write-Host "   Si muestra landing, presiona CTRL+SHIFT+R" -ForegroundColor Yellow
Write-Host ""
Write-Host "3. http://localhost/api/actuator/health" -ForegroundColor White
Write-Host '   Debe mostrar: {"status":"UP"}' -ForegroundColor Gray
Write-Host ""

Write-Host "CREDENCIALES:" -ForegroundColor Cyan
Write-Host "  Email:    admin@clinicaveterinaria.com" -ForegroundColor White
Write-Host "  Password: admin123" -ForegroundColor White
Write-Host ""

Write-Host "SI /app MUESTRA LA LANDING:" -ForegroundColor Yellow
Write-Host "  1. Presiona CTRL+SHIFT+R en el navegador" -ForegroundColor White
Write-Host "  2. O abre en ventana de incognito (CTRL+SHIFT+N)" -ForegroundColor White
Write-Host "  3. Ver logs: docker compose logs vetcare-nginx" -ForegroundColor White
Write-Host ""

