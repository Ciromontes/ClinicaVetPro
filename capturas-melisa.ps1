# =====================================================
# VERIFICACION FINAL Y CAPTURAS - Para Melisa
# =====================================================

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "VERIFICACION FINAL - CLINICAVETPRO" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro

# CAPTURA 1: Estado de servicios
Write-Host "CAPTURA 1: Estado de contenedores Docker" -ForegroundColor Yellow
Write-Host "==========================================" -ForegroundColor Yellow
docker compose ps
Write-Host ""
Write-Host "[TOMAR CAPTURA] Mostrar todos los servicios en estado 'Up'" -ForegroundColor Green
Write-Host ""
Read-Host "Presiona Enter cuando hayas tomado la captura"

# CAPTURA 2: Logs del backend
Write-Host "`nCAPTURA 2: Logs del Backend (BCrypt y usuarios)" -ForegroundColor Yellow
Write-Host "=================================================" -ForegroundColor Yellow
docker compose logs vetcare-backend --tail=60 | Select-String "Usuario.*creado|BCrypt|Login|DataInitializer"
Write-Host ""
Write-Host "[TOMAR CAPTURA] Mostrar logs de usuarios creados con BCrypt" -ForegroundColor Green
Write-Host ""
Read-Host "Presiona Enter cuando hayas tomado la captura"

# CAPTURA 3: Prueba de endpoints
Write-Host "`nCAPTURA 3: Verificacion de Endpoints" -ForegroundColor Yellow
Write-Host "======================================" -ForegroundColor Yellow
Write-Host ""
Write-Host "Abre estos enlaces en tu navegador:" -ForegroundColor Cyan
Write-Host "  1. http://localhost/ (Landing Page)" -ForegroundColor White
Write-Host "  2. http://localhost/app (Frontend - Login)" -ForegroundColor White
Write-Host "  3. http://localhost/api/actuator/health (API Health)" -ForegroundColor White
Write-Host ""
Write-Host "[TOMAR CAPTURAS] De cada pagina funcionando" -ForegroundColor Green
Write-Host ""
Read-Host "Presiona Enter cuando hayas tomado las capturas"

# CAPTURA 4: Postman - Login exitoso
Write-Host "`nCAPTURA 4: Prueba de Login en Postman" -ForegroundColor Yellow
Write-Host "=======================================" -ForegroundColor Yellow
Write-Host ""
Write-Host "Configuracion de Postman:" -ForegroundColor Cyan
Write-Host "  Metodo: POST" -ForegroundColor White
Write-Host "  URL: http://localhost:8080/api/auth/login" -ForegroundColor White
Write-Host "  Headers:" -ForegroundColor White
Write-Host "    Content-Type: application/json" -ForegroundColor Gray
Write-Host ""
Write-Host "  Body (raw JSON):" -ForegroundColor White
Write-Host '  {' -ForegroundColor Gray
Write-Host '    "email": "admin@clinicaveterinaria.com",' -ForegroundColor Gray
Write-Host '    "password": "admin123"' -ForegroundColor Gray
Write-Host '  }' -ForegroundColor Gray
Write-Host ""
Write-Host "[ACCION] Ejecuta el request en Postman" -ForegroundColor Yellow
Write-Host "[TOMAR CAPTURA] Mostrar el token JWT generado" -ForegroundColor Green
Write-Host ""
Read-Host "Presiona Enter cuando hayas tomado la captura"

# CAPTURA 5: Postman - Consulta con token
Write-Host "`nCAPTURA 5: Consulta Autenticada (con JWT)" -ForegroundColor Yellow
Write-Host "===========================================" -ForegroundColor Yellow
Write-Host ""
Write-Host "Configuracion de Postman:" -ForegroundColor Cyan
Write-Host "  Metodo: GET" -ForegroundColor White
Write-Host "  URL: http://localhost:8080/api/mascotas/mias" -ForegroundColor White
Write-Host "  Headers:" -ForegroundColor White
Write-Host "    Authorization: Bearer [PEGAR_TOKEN_DEL_PASO_ANTERIOR]" -ForegroundColor Gray
Write-Host ""
Write-Host "[ACCION] Copia el token del paso 4 y pegalo en Authorization" -ForegroundColor Yellow
Write-Host "[TOMAR CAPTURA] Mostrar lista de mascotas retornada" -ForegroundColor Green
Write-Host ""
Read-Host "Presiona Enter cuando hayas tomado la captura"

# CAPTURA 6: Postman - Login fallido
Write-Host "`nCAPTURA 6: Login con Contrasena Incorrecta" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Yellow
Write-Host ""
Write-Host "Configuracion de Postman:" -ForegroundColor Cyan
Write-Host "  Metodo: POST" -ForegroundColor White
Write-Host "  URL: http://localhost:8080/api/auth/login" -ForegroundColor White
Write-Host "  Body (raw JSON):" -ForegroundColor White
Write-Host '  {' -ForegroundColor Gray
Write-Host '    "email": "admin@clinicaveterinaria.com",' -ForegroundColor Gray
Write-Host '    "password": "wrongpassword"' -ForegroundColor Gray
Write-Host '  }' -ForegroundColor Gray
Write-Host ""
Write-Host "[ACCION] Ejecuta el request con password incorrecta" -ForegroundColor Yellow
Write-Host "[TOMAR CAPTURA] Mostrar error 401 Unauthorized" -ForegroundColor Green
Write-Host ""
Read-Host "Presiona Enter cuando hayas tomado la captura"

# CAPTURA 7: Logs de login fallido
Write-Host "`nCAPTURA 7: Logs del Login Fallido" -ForegroundColor Yellow
Write-Host "===================================" -ForegroundColor Yellow
docker compose logs vetcare-backend --tail=20 | Select-String "Login|login|WARN|password"
Write-Host ""
Write-Host "[TOMAR CAPTURA] Mostrar logs WARN de login fallido" -ForegroundColor Green
Write-Host ""
Read-Host "Presiona Enter cuando hayas tomado la captura"

# CAPTURA 8: Pruebas unitarias
Write-Host "`nCAPTURA 8: Ejecutar Pruebas Unitarias" -ForegroundColor Yellow
Write-Host "=======================================" -ForegroundColor Yellow
Write-Host ""
Write-Host "Ejecutando tests..." -ForegroundColor Cyan
Write-Host ""

# Ejecutar tests desde el contenedor
docker compose exec -T vetcare-backend sh -c "cd /app && java -cp app.jar org.springframework.boot.loader.JarLauncher test 2>&1" | Select-String "Tests run|BUILD SUCCESS|FAILURE"

Write-Host ""
Write-Host "[INFO] Si los tests no se ejecutaron desde Docker, puedes:" -ForegroundColor Yellow
Write-Host "  1. Ejecutarlos localmente: mvn clean test" -ForegroundColor White
Write-Host "  2. Mostrar capturas de tests pre-ejecutados" -ForegroundColor White
Write-Host ""
Write-Host "[TOMAR CAPTURA] Mostrar resultados: Tests run: X, Failures: 0" -ForegroundColor Green
Write-Host ""
Read-Host "Presiona Enter cuando hayas tomado la captura"

# RESUMEN FINAL
Write-Host "`n=========================================" -ForegroundColor Green
Write-Host "CAPTURAS COMPLETADAS" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Resumen de capturas tomadas:" -ForegroundColor Cyan
Write-Host "  1. Estado de servicios Docker (docker compose ps)" -ForegroundColor White
Write-Host "  2. Logs de usuarios creados con BCrypt" -ForegroundColor White
Write-Host "  3. Landing Page funcionando" -ForegroundColor White
Write-Host "  4. Frontend con formulario de login" -ForegroundColor White
Write-Host "  5. API Health Check (JSON response)" -ForegroundColor White
Write-Host "  6. Postman: Login exitoso con token JWT" -ForegroundColor White
Write-Host "  7. Postman: Consulta autenticada de mascotas" -ForegroundColor White
Write-Host "  8. Postman: Login fallido (401 Unauthorized)" -ForegroundColor White
Write-Host "  9. Logs de login fallido (WARN)" -ForegroundColor White
Write-Host "  10. Resultados de pruebas unitarias" -ForegroundColor White
Write-Host ""
Write-Host "LISTO PARA EDITAR VIDEO" -ForegroundColor Green -BackgroundColor DarkGreen
Write-Host ""
Write-Host "Comandos para cerrar el sistema cuando termines:" -ForegroundColor Yellow
Write-Host "  docker compose stop     (detener sin borrar)" -ForegroundColor White
Write-Host "  docker compose down     (detener y limpiar)" -ForegroundColor White
Write-Host ""

