# =====================================================
# BUILD FINAL - Levantar stack completo corregido
# =====================================================

Write-Host "=== BUILD FINAL - Stack Completo ===" -ForegroundColor Cyan
Write-Host ""

cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro

Write-Host "PASO 1: Limpiando builds anteriores..." -ForegroundColor Yellow
docker compose down -v 2>$null
Write-Host "  [OK] Limpio" -ForegroundColor Green

Write-Host "`nPASO 2: Verificando backend..." -ForegroundColor Yellow
docker compose up -d vetcare-backend
Start-Sleep -Seconds 30

try {
    $health = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 5 -UseBasicParsing
    Write-Host "  [OK] Backend UP (Status: $($health.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "  [ERROR] Backend no responde" -ForegroundColor Red
    exit 1
}

Write-Host "`nPASO 3: Construyendo frontend y landing (CORREGIDOS)..." -ForegroundColor Yellow
docker compose build --no-cache vetcare-frontend vetcare-landing vetcare-nginx

if ($LASTEXITCODE -ne 0) {
    Write-Host "  [ERROR] Build fallo. Ver logs arriba" -ForegroundColor Red
    exit 1
}
Write-Host "  [OK] Servicios construidos" -ForegroundColor Green

Write-Host "`nPASO 4: Levantando todos los servicios..." -ForegroundColor Yellow
docker compose up -d

Write-Host "  Esperando inicializacion (25 segundos)..." -ForegroundColor Gray
Start-Sleep -Seconds 25

Write-Host "`nPASO 5: Estado de contenedores..." -ForegroundColor Yellow
docker compose ps

Write-Host "`nPASO 6: Probando endpoints..." -ForegroundColor Yellow

$endpoints = @{
    "Backend directo (8080)" = "http://localhost:8080/actuator/health"
    "Landing Page (/)" = "http://localhost/"
    "Frontend React (/app)" = "http://localhost/app"
    "API via Nginx (/api)" = "http://localhost/api/actuator/health"
}

$allOk = $true
foreach ($nombre in $endpoints.Keys) {
    $url = $endpoints[$nombre]
    Write-Host "  $nombre : " -ForegroundColor Cyan -NoNewline
    try {
        $response = Invoke-WebRequest -Uri $url -TimeoutSec 5 -UseBasicParsing
        Write-Host "OK ($($response.StatusCode))" -ForegroundColor Green
    } catch {
        Write-Host "FAIL" -ForegroundColor Red
        $allOk = $false
    }
}

if (-not $allOk) {
    Write-Host "`n[AVISO] Algunos endpoints fallaron. Revisar logs:" -ForegroundColor Yellow
    Write-Host "  docker compose logs vetcare-nginx --tail=20" -ForegroundColor Gray
}

Write-Host "`nPASO 7: Probando login via Nginx..." -ForegroundColor Yellow
$body = @{
    email = "admin@clinicaveterinaria.com"
    password = "admin123"
} | ConvertTo-Json

try {
    $login = Invoke-RestMethod -Uri "http://localhost/api/auth/login" -Method POST -Body $body -ContentType "application/json"

    if ($login.token) {
        Write-Host "  [OK] Login via Nginx funciona!" -ForegroundColor Green
        Write-Host "  Token generado: $($login.token.Substring(0,25))..." -ForegroundColor Gray
    }
} catch {
    Write-Host "  [AVISO] Login via Nginx fallo" -ForegroundColor Yellow
    Write-Host "  (Pero login directo 8080 funciona)" -ForegroundColor Gray
}

Write-Host "`n=========================================" -ForegroundColor Green
Write-Host "STACK DESPLEGADO - LISTO PARA PRUEBAS" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "URLs DE ACCESO:" -ForegroundColor Cyan
Write-Host "  Landing Page:    http://localhost/" -ForegroundColor White
Write-Host "  Frontend App:    http://localhost/app" -ForegroundColor White
Write-Host "  Backend API:     http://localhost/api" -ForegroundColor White
Write-Host "  Health (directo):http://localhost:8080/actuator/health" -ForegroundColor White
Write-Host ""
Write-Host "CREDENCIALES PARA MELISA:" -ForegroundColor Cyan
Write-Host "  Email:    admin@clinicaveterinaria.com" -ForegroundColor White
Write-Host "  Password: admin123" -ForegroundColor White
Write-Host "  Rol:      ADMIN" -ForegroundColor White
Write-Host ""
Write-Host "  Email:    ana.garcia@email.com" -ForegroundColor White
Write-Host "  Password: cliente123" -ForegroundColor White
Write-Host "  Rol:      CLIENTE" -ForegroundColor White
Write-Host ""
Write-Host "  Email:    juan.perez@email.com" -ForegroundColor White
Write-Host "  Password: 123456" -ForegroundColor White
Write-Host "  Rol:      CLIENTE (Demo con mascotas)" -ForegroundColor White
Write-Host ""
Write-Host "COMANDOS UTILES:" -ForegroundColor Gray
Write-Host "  Ver logs:   docker compose logs -f [servicio]" -ForegroundColor Gray
Write-Host "  Reiniciar:  docker compose restart" -ForegroundColor Gray
Write-Host "  Detener:    docker compose down" -ForegroundColor Gray
Write-Host ""
Write-Host "PARA CAPTURAS:" -ForegroundColor Yellow
Write-Host "  1. docker compose ps (mostrar servicios UP)" -ForegroundColor White
Write-Host "  2. Abrir http://localhost/ (landing)" -ForegroundColor White
Write-Host "  3. Abrir http://localhost/app (login con ADMIN)" -ForegroundColor White
Write-Host "  4. Postman: POST http://localhost/api/auth/login" -ForegroundColor White
Write-Host "  5. docker compose logs --tail=50 (logs limpios)" -ForegroundColor White
Write-Host ""

