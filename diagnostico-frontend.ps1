# Diagnostico rapido de frontend y nginx

Write-Host "`n[DIAGNOSTICO] Verificando frontend..." -ForegroundColor Cyan

Write-Host "`n1. Estado de contenedores:" -ForegroundColor Yellow
docker compose ps

Write-Host "`n2. Logs de Nginx (ultimas 30 lineas):" -ForegroundColor Yellow
docker compose logs vetcare-nginx --tail=30

Write-Host "`n3. Logs de Frontend (ultimas 30 lineas):" -ForegroundColor Yellow
docker compose logs vetcare-frontend --tail=30

Write-Host "`n4. Verificar si frontend responde directamente:" -ForegroundColor Yellow
Write-Host "   Probando http://vetcare-frontend:80 desde nginx..." -ForegroundColor Gray
docker compose exec vetcare-nginx wget -O- http://vetcare-frontend:80 2>&1 | Select-String -Pattern "connected|failed|error" -Context 2

Write-Host ""

