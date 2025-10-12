# =====================================================
# Script para subir todos los cambios a GitHub
# =====================================================

Write-Host "`n[GIT] Preparando commits para GitHub..." -ForegroundColor Cyan
Write-Host "=========================================`n" -ForegroundColor Cyan

cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro

# PASO 1: Ver estado actual
Write-Host "[PASO 1] Estado actual del repositorio:" -ForegroundColor Yellow
git status

# PASO 2: Agregar todos los cambios
Write-Host "`n[PASO 2] Agregando todos los cambios..." -ForegroundColor Yellow
git add .

# PASO 3: Ver qué se va a commitear
Write-Host "`n[PASO 3] Archivos que se van a commitear:" -ForegroundColor Yellow
git status

# PASO 4: Hacer commit con mensaje descriptivo
Write-Host "`n[PASO 4] Creando commit..." -ForegroundColor Yellow
git commit -m "feat: Dockerizacion completa + fixes de seguridad y configuracion

- Backend:
  * Agregado BCryptPasswordEncoder para encriptar contraseñas
  * Configurado Actuator en /api/actuator/health
  * Actualizado SecurityConfig con CORS para localhost
  * Agregado DataInitializer con usuarios de prueba

- Frontend:
  * Configurado Vite con base: '/app/' para servir correctamente
  * Corregido Dockerfile multi-stage con npm ci
  * Agregado nginx.conf con MIME types correctos

- Nginx:
  * Configurado proxy_pass para /api/ (mantener prefijo)
  * Configurado proxy_pass para /app/ (rewrite sin prefijo)
  * Agregados headers CORS y timeouts

- Scripts PowerShell:
  * fix-rapido.ps1 - Rebuild rapido del backend
  * rebuild-frontend.ps1 - Rebuild del frontend
  * reiniciar-nginx.ps1 - Reinicio rapido de nginx
  * check-status.ps1 - Verificacion de servicios
  * diagnostico-frontend.ps1 - Debug del frontend
  * INSTRUCCIONES_MELISA.md - Guia para pruebas

- Docker Compose:
  * 4 servicios: backend, frontend, landing, nginx
  * Red compartida vetcare-network
  * Healthchecks configurados
  * Volumenes para persistencia

Stack completamente funcional:
- Landing: http://localhost/
- Frontend: http://localhost/app
- Backend API: http://localhost/api
- Health: http://localhost/api/actuator/health"

if ($LASTEXITCODE -eq 0) {
    Write-Host "  [OK] Commit creado exitosamente`n" -ForegroundColor Green
} else {
    Write-Host "  [ERROR] Error al crear commit" -ForegroundColor Red
    Write-Host "  Puede que no haya cambios para commitear`n" -ForegroundColor Yellow
}

# PASO 5: Ver el log del ultimo commit
Write-Host "[PASO 5] Ultimo commit:" -ForegroundColor Yellow
git log -1 --oneline

# PASO 6: Push a GitHub
Write-Host "`n[PASO 6] Subiendo cambios a GitHub..." -ForegroundColor Yellow
Write-Host "  Ejecutando: git push origin main`n" -ForegroundColor Gray

git push origin main

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n=========================================" -ForegroundColor Green
    Write-Host "[OK] CAMBIOS SUBIDOS A GITHUB" -ForegroundColor Green
    Write-Host "=========================================" -ForegroundColor Green
} else {
    Write-Host "`n=========================================" -ForegroundColor Red
    Write-Host "[ERROR] Error al subir a GitHub" -ForegroundColor Red
    Write-Host "=========================================" -ForegroundColor Red
    Write-Host "`nPosibles causas:" -ForegroundColor Yellow
    Write-Host "  1. No tienes permisos en el repositorio" -ForegroundColor White
    Write-Host "  2. Necesitas autenticarte (git credential manager)" -ForegroundColor White
    Write-Host "  3. La rama remota tiene cambios (hacer git pull primero)" -ForegroundColor White
    Write-Host "`nSolucion:" -ForegroundColor Cyan
    Write-Host "  git pull origin main --rebase" -ForegroundColor White
    Write-Host "  git push origin main" -ForegroundColor White
}

Write-Host ""

