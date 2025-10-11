# =====================================================
# REINTENTAR - Rebuild rapido con las correcciones
# =====================================================

Write-Host "=== REINTENTAR BUILD - ClinicaVetPro ===" -ForegroundColor Cyan
Write-Host ""

cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro

# PASO 1: Detener contenedores
Write-Host "PASO 1: Deteniendo contenedores..." -ForegroundColor Yellow
docker compose down -v 2>$null
Write-Host "  [OK] Contenedores detenidos" -ForegroundColor Green

# PASO 2: Rebuild backend
Write-Host "`nPASO 2: Reconstruyendo backend (3-5 min)..." -ForegroundColor Yellow
docker compose build --no-cache vetcare-backend

if ($LASTEXITCODE -ne 0) {
    Write-Host "  [ERROR] Build fallo" -ForegroundColor Red
    exit 1
}
Write-Host "  [OK] Backend construido" -ForegroundColor Green

# PASO 3: Levantar backend
Write-Host "`nPASO 3: Levantando backend..." -ForegroundColor Yellow
docker compose up -d vetcare-backend

Write-Host "  Esperando 60 segundos..." -ForegroundColor Gray
Start-Sleep -Seconds 60

# PASO 4: Verificar backend
Write-Host "`nPASO 4: Verificando backend..." -ForegroundColor Yellow

$intentos = 0
$backendOk = $false

while ($intentos -lt 5 -and -not $backendOk) {
    $intentos++
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 5 -UseBasicParsing
        if ($response.StatusCode -eq 200) {
            Write-Host "  [OK] Backend funcionando!" -ForegroundColor Green
            $backendOk = $true
        }
    } catch {
        Write-Host "  Intento $intentos/5..." -ForegroundColor Gray
        Start-Sleep -Seconds 10
    }
}

if (-not $backendOk) {
    Write-Host "`n[ERROR] Backend no responde. Ultimos logs:" -ForegroundColor Red
    docker compose logs vetcare-backend --tail=50
    Write-Host "`n[DEBUG] Verificar errores de H2 o permisos..." -ForegroundColor Yellow
    exit 1
}

# PASO 5: Verificar usuarios BCrypt
Write-Host "`nPASO 5: Verificando usuarios creados..." -ForegroundColor Yellow
$logs = docker compose logs vetcare-backend

if ($logs -match "Usuario.*creado|Encriptando|BCrypt") {
    Write-Host "  [OK] Usuarios encontrados:" -ForegroundColor Green
    $logs | Select-String "Usuario.*creado|Encriptando" | Select-Object -First 5 | ForEach-Object {
        Write-Host "    $_" -ForegroundColor Gray
    }
} else {
    Write-Host "  [AVISO] No se ven logs de usuarios (puede estar OK)" -ForegroundColor Yellow
}

# PASO 6: Probar login
Write-Host "`nPASO 6: Probando login ADMIN..." -ForegroundColor Yellow

$body = @{
    email = "admin@clinicaveterinaria.com"
    password = "admin123"
} | ConvertTo-Json

try {
    $loginResponse = Invoke-RestMethod -Uri "http://localhost:8080/api/auth/login" -Method POST -Body $body -ContentType "application/json"

    if ($loginResponse.token) {
        Write-Host "  [OK] Login exitoso!" -ForegroundColor Green
        Write-Host "  Token: $($loginResponse.token.Substring(0,20))..." -ForegroundColor Gray
    }
} catch {
    Write-Host "  [ERROR] Login fallo:" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red

    Write-Host "`n  Verificando logs de login..." -ForegroundColor Yellow
    docker compose logs vetcare-backend --tail=20 | Select-String "login|Login|BCrypt"
    exit 1
}

# PASO 7: Build otros servicios
Write-Host "`nPASO 7: Construyendo frontend y landing..." -ForegroundColor Yellow
docker compose build vetcare-frontend vetcare-landing vetcare-nginx

# PASO 8: Levantar todo
Write-Host "`nPASO 8: Levantando todos los servicios..." -ForegroundColor Yellow
docker compose up -d

Start-Sleep -Seconds 15

# PASO 9: Estado final
Write-Host "`nESTADO FINAL:" -ForegroundColor Yellow
docker compose ps

# PASO 10: Pruebas finales
Write-Host "`nPRUEBAS FINALES:" -ForegroundColor Yellow

Write-Host "  Backend directo (8080): " -ForegroundColor Cyan -NoNewline
try {
    Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 3 -UseBasicParsing | Out-Null
    Write-Host "OK" -ForegroundColor Green
} catch { Write-Host "FAIL" -ForegroundColor Red }

Write-Host "  Landing (/):            " -ForegroundColor Cyan -NoNewline
try {
    Invoke-WebRequest -Uri "http://localhost/" -TimeoutSec 3 -UseBasicParsing | Out-Null
    Write-Host "OK" -ForegroundColor Green
} catch { Write-Host "FAIL" -ForegroundColor Red }

Write-Host "  Frontend (/app):        " -ForegroundColor Cyan -NoNewline
try {
    Invoke-WebRequest -Uri "http://localhost/app" -TimeoutSec 3 -UseBasicParsing | Out-Null
    Write-Host "OK" -ForegroundColor Green
} catch { Write-Host "FAIL" -ForegroundColor Red }

Write-Host "  API via Nginx (/api):   " -ForegroundColor Cyan -NoNewline
try {
    Invoke-WebRequest -Uri "http://localhost/api/actuator/health" -TimeoutSec 3 -UseBasicParsing | Out-Null
    Write-Host "OK" -ForegroundColor Green
} catch { Write-Host "FAIL" -ForegroundColor Red }

# INFO FINAL
Write-Host "`n=========================================" -ForegroundColor Green
Write-Host "SISTEMA LISTO" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "URLs de acceso:" -ForegroundColor Cyan
Write-Host "  Landing Page:  http://localhost/" -ForegroundColor White
Write-Host "  Frontend App:  http://localhost/app" -ForegroundColor White
Write-Host "  Backend API:   http://localhost/api" -ForegroundColor White
Write-Host "  Health Check:  http://localhost/api/actuator/health" -ForegroundColor White
Write-Host ""
Write-Host "Credenciales de prueba:" -ForegroundColor Cyan
Write-Host "  ADMIN:         admin@clinicaveterinaria.com / admin123" -ForegroundColor White
Write-Host "  VETERINARIO:   ana.vet@clinicaveterinaria.com / vet123" -ForegroundColor White
Write-Host "  CLIENTE:       ana.garcia@email.com / cliente123" -ForegroundColor White
Write-Host ""
Write-Host "Comandos utiles:" -ForegroundColor Gray
Write-Host "  Ver logs:      docker compose logs -f vetcare-backend" -ForegroundColor Gray
Write-Host "  Reiniciar:     docker compose restart" -ForegroundColor Gray
Write-Host "  Detener:       docker compose down" -ForegroundColor Gray
Write-Host ""

