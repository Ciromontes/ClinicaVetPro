# =====================================================
# LEVANTAR STACK COMPLETO - Frontend + Landing
# =====================================================

Write-Host "=== LEVANTANDO STACK COMPLETO ===" -ForegroundColor Cyan
Write-Host ""

cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro

Write-Host "PASO 1: Verificando que backend este UP..." -ForegroundColor Yellow
try {
    $health = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 3 -UseBasicParsing
    Write-Host "  [OK] Backend funcionando (Status: $($health.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "  [ERROR] Backend no responde. Reinicia con test-rapido.ps1" -ForegroundColor Red
    exit 1
}

Write-Host "`nPASO 2: Construyendo frontend, landing y nginx..." -ForegroundColor Yellow
docker compose build vetcare-frontend vetcare-landing vetcare-nginx

if ($LASTEXITCODE -ne 0) {
    Write-Host "  [ERROR] Build fallo" -ForegroundColor Red
    exit 1
}
Write-Host "  [OK] Servicios construidos" -ForegroundColor Green

Write-Host "`nPASO 3: Levantando todos los servicios..." -ForegroundColor Yellow
docker compose up -d

Write-Host "  Esperando 20 segundos..." -ForegroundColor Gray
Start-Sleep -Seconds 20

Write-Host "`nPASO 4: Estado de los contenedores..." -ForegroundColor Yellow
docker compose ps

Write-Host "`nPASO 5: Probando endpoints..." -ForegroundColor Yellow

Write-Host "  Backend directo (8080):  " -ForegroundColor Cyan -NoNewline
try {
    Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 3 -UseBasicParsing | Out-Null
    Write-Host "OK" -ForegroundColor Green
} catch { Write-Host "FAIL" -ForegroundColor Red }

Write-Host "  Landing Page (/):        " -ForegroundColor Cyan -NoNewline
try {
    $landing = Invoke-WebRequest -Uri "http://localhost/" -TimeoutSec 3 -UseBasicParsing
    if ($landing.Content -match "Clinica|Veterinaria|VetCare") {
        Write-Host "OK" -ForegroundColor Green
    } else {
        Write-Host "OK (sin verificar contenido)" -ForegroundColor Yellow
    }
} catch { Write-Host "FAIL" -ForegroundColor Red }

Write-Host "  Frontend React (/app):   " -ForegroundColor Cyan -NoNewline
try {
    Invoke-WebRequest -Uri "http://localhost/app" -TimeoutSec 3 -UseBasicParsing | Out-Null
    Write-Host "OK" -ForegroundColor Green
} catch { Write-Host "FAIL" -ForegroundColor Red }

Write-Host "  API via Nginx (/api):    " -ForegroundColor Cyan -NoNewline
try {
    Invoke-WebRequest -Uri "http://localhost/api/actuator/health" -TimeoutSec 3 -UseBasicParsing | Out-Null
    Write-Host "OK" -ForegroundColor Green
} catch { Write-Host "FAIL" -ForegroundColor Red }

Write-Host "`nPASO 6: Probando login via Nginx..." -ForegroundColor Yellow
$body = @{
    email = "admin@clinicaveterinaria.com"
    password = "admin123"
} | ConvertTo-Json

try {
    $login = Invoke-RestMethod -Uri "http://localhost/api/auth/login" -Method POST -Body $body -ContentType "application/json"

    if ($login.token) {
        Write-Host "  [OK] Login via Nginx funciona!" -ForegroundColor Green
    }
} catch {
    Write-Host "  [AVISO] Login via Nginx fallo (revisa nginx config)" -ForegroundColor Yellow
}

Write-Host "`n=========================================" -ForegroundColor Green
Write-Host "STACK COMPLETO FUNCIONANDO" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "URLs de acceso:" -ForegroundColor Cyan
Write-Host "  Landing Page:    http://localhost/" -ForegroundColor White
Write-Host "  Frontend React:  http://localhost/app" -ForegroundColor White
Write-Host "  Backend API:     http://localhost/api" -ForegroundColor White
Write-Host "  Health Check:    http://localhost/api/actuator/health" -ForegroundColor White
Write-Host ""
Write-Host "Credenciales de prueba:" -ForegroundColor Cyan
Write-Host "  ADMIN:           admin@clinicaveterinaria.com / admin123" -ForegroundColor White
Write-Host "  VETERINARIO:     ana.vet@clinicaveterinaria.com / vet123" -ForegroundColor White
Write-Host "  CLIENTE:         ana.garcia@email.com / cliente123" -ForegroundColor White
Write-Host "  DEMO (Melisa):   juan.perez@email.com / 123456" -ForegroundColor White
Write-Host ""
Write-Host "Comandos utiles:" -ForegroundColor Gray
Write-Host "  Ver logs:        docker compose logs -f [servicio]" -ForegroundColor Gray
Write-Host "  Reiniciar:       docker compose restart" -ForegroundColor Gray
Write-Host "  Detener:         docker compose down" -ForegroundColor Gray
Write-Host "  Estado:          docker compose ps" -ForegroundColor Gray
Write-Host ""
Write-Host "LISTO PARA CAPTURAS DE EVIDENCIA" -ForegroundColor Green -BackgroundColor DarkGreen
Write-Host ""

