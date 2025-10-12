# =====================================================
# VERIFICAR Y CORREGIR DOCKERFILES
# =====================================================

Write-Host "=== VERIFICANDO DOCKERFILES ===" -ForegroundColor Cyan
Write-Host ""

cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro

Write-Host "Verificando estructura de Docker..." -ForegroundColor Yellow

$dockerfiles = @{
    "Backend" = ".\Dockerfile"
    "Frontend" = ".\frontend\Dockerfile"
    "Landing" = ".\landing-page\Dockerfile"
}

$todoOk = $true
foreach ($servicio in $dockerfiles.Keys) {
    $ruta = $dockerfiles[$servicio]
    if (Test-Path $ruta) {
        Write-Host "  [OK] $servicio : $ruta" -ForegroundColor Green
    } else {
        Write-Host "  [FALTA] $servicio : $ruta" -ForegroundColor Red
        $todoOk = $false
    }
}

if (-not $todoOk) {
    Write-Host "`n[ERROR] Faltan Dockerfiles. Abortando..." -ForegroundColor Red
    exit 1
}

Write-Host "`n[OK] Todos los Dockerfiles encontrados" -ForegroundColor Green

Write-Host "`nVerificando docker-compose.yml..." -ForegroundColor Yellow
if (Test-Path ".\docker-compose.yml") {
    Write-Host "  [OK] docker-compose.yml encontrado" -ForegroundColor Green
} else {
    Write-Host "  [ERROR] docker-compose.yml no encontrado" -ForegroundColor Red
    exit 1
}

Write-Host "`n=========================================" -ForegroundColor Green
Write-Host "ESTRUCTURA CORRECTA - LISTO PARA BUILD" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Siguiente paso: Ejecutar levantar-stack.ps1" -ForegroundColor Cyan
Write-Host ""

