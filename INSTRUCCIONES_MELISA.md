# 📋 INSTRUCCIONES PARA MELISA - ClinicaVetPro
# Configuración y Pruebas para Video de Evidencia

## 🎯 OBJETIVO
Desplegar el sistema completo (Backend + Frontend + Landing Page) en Docker 
y realizar las pruebas del guion para el video de evidencia.

---

## 📁 PASO 1: ORGANIZAR REPOSITORIOS EN TU PC

### Estructura Recomendada:

Crea una carpeta principal y clona los 3 repositorios dentro:

```
C:\ClinicaVetPro\                          (Carpeta principal)
├── backend\                                (Repositorio Backend)
│   ├── src\
│   ├── pom.xml
│   ├── Dockerfile
│   ├── docker-compose.yml                 ⭐ ARCHIVO PRINCIPAL
│   └── ...
├── frontend\                               (Repositorio Frontend)
│   ├── src\
│   ├── package.json
│   ├── Dockerfile
│   └── ...
└── landing-page\                           (Repositorio Landing Page)
    ├── nginx\
    ├── css\
    ├── js\
    ├── Dockerfile
    └── ...
```

### Comandos para Clonar (en PowerShell):

```powershell
# 1. Crear carpeta principal
mkdir C:\ClinicaVetPro
cd C:\ClinicaVetPro

# 2. Clonar Backend
git clone https://github.com/TU_USUARIO/ClinicaVetPro-Backend.git backend

# 3. Clonar Frontend
git clone https://github.com/TU_USUARIO/ClinicaVetPro-Frontend.git frontend

# 4. Clonar Landing Page
git clone https://github.com/TU_USUARIO/ClinicaVetPro-Landing.git landing-page

# 5. Verificar estructura
tree /F /A
```

---

## ⚙️ PASO 2: AJUSTAR DOCKER-COMPOSE.YML

El archivo `docker-compose.yml` debe estar en la carpeta **backend** y 
apuntar correctamente a los otros repositorios:

**Ubicación:** `C:\ClinicaVetPro\backend\docker-compose.yml`

**Verificar que tenga estas rutas:**

```yaml
services:
  vetcare-backend:
    build:
      context: .                # Backend está en la raíz (.)
      dockerfile: Dockerfile

  vetcare-frontend:
    build:
      context: ../frontend      # Frontend está un nivel arriba
      dockerfile: Dockerfile

  vetcare-landing:
    build:
      context: ../landing-page  # Landing está un nivel arriba
      dockerfile: Dockerfile
```

---

## 🚀 PASO 3: INICIAR DOCKER DESKTOP

### 3.1 Abrir Docker Desktop

1. Abre **Docker Desktop** en Windows
2. Espera a que el ícono de Docker en la barra de tareas esté en **verde** ✅
3. Asegúrate de ver "Docker Desktop is running"

### 3.2 Verificar Docker (Opcional)

Abre PowerShell y ejecuta:

```powershell
docker --version
docker compose version
docker ps
```

Deberías ver las versiones instaladas y una lista vacía de contenedores.

---

## 🏗️ PASO 4: CONSTRUIR Y LEVANTAR EL SISTEMA

### 4.1 Ir a la carpeta del Backend

```powershell
cd C:\ClinicaVetPro\backend
```

### 4.2 Limpiar ambiente (si es la primera vez)

```powershell
docker compose down -v
```

### 4.3 Construir y Levantar TODO el Stack

```powershell
docker compose up -d --build
```

**¿Qué hace este comando?**
- `up`: Levanta los servicios
- `-d`: En modo detached (segundo plano)
- `--build`: Construye las imágenes desde cero

**⏰ Tiempo estimado:** 5-8 minutos

Verás algo como:

```
[+] Building 245.3s (45/45) FINISHED
[+] Running 5/5
 ✔ Network vetcare-network created
 ✔ Container vetcare-backend started
 ✔ Container vetcare-frontend started
 ✔ Container vetcare-landing started
 ✔ Container vetcare-nginx started
```

---

## 🔍 PASO 5: VERIFICAR QUE TODO ESTÉ FUNCIONANDO

### 5.1 Ver Estado de Contenedores

```powershell
docker compose ps
```

**Resultado esperado:** Todos los servicios en estado **"Up"**

```
NAME                IMAGE                   STATUS
vetcare-backend     vetcare-backend:latest  Up 2 minutes (healthy)
vetcare-frontend    vetcare-frontend:latest Up 2 minutes
vetcare-landing     vetcare-landing:latest  Up 2 minutes
vetcare-nginx       nginx:alpine            Up 2 minutes
```

### 5.2 Probar Endpoints en el Navegador

Abre estos enlaces en tu navegador:

1. **Landing Page:** http://localhost/
   - ✅ Deberías ver la página institucional de la clínica

2. **Frontend React:** http://localhost/app
   - ✅ Deberías ver el formulario de login

3. **API Health Check:** http://localhost/api/actuator/health
   - ✅ Deberías ver: `{"status":"UP"}`

4. **Backend Directo:** http://localhost:8080/actuator/health
   - ✅ Deberías ver: `{"status":"UP"}`

### 5.3 Ver Logs (Opcional)

```powershell
# Ver logs del backend
docker compose logs vetcare-backend --tail=50

# Ver logs de todos los servicios
docker compose logs --tail=30
```

---

## 🧪 PASO 6: PRUEBAS PARA EL VIDEO (GUION DE MELISA)

### 6.1 Preparar Postman

**Importar colección o crear requests manualmente:**

#### Request 1: Login Exitoso

```
Método: POST
URL: http://localhost/api/auth/login
Headers:
  Content-Type: application/json
Body (raw JSON):
{
  "email": "admin@clinicaveterinaria.com",
  "password": "admin123"
}
```

**Resultado esperado:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "nombre": "Administrador",
  "email": "admin@clinicaveterinaria.com",
  "rol": "ADMIN"
}
```

#### Request 2: Consultar Mascotas (Requiere Token)

```
Método: GET
URL: http://localhost/api/mascotas/mias
Headers:
  Content-Type: application/json
  Authorization: Bearer {TOKEN_DEL_PASO_ANTERIOR}
```

**Resultado esperado:** Lista de mascotas del usuario

#### Request 3: Login con Contraseña Incorrecta

```
Método: POST
URL: http://localhost/api/auth/login
Body:
{
  "email": "admin@clinicaveterinaria.com",
  "password": "wrongpassword"
}
```

**Resultado esperado:** Error 401 Unauthorized

---

## 📸 PASO 7: CAPTURAS PARA EVIDENCIA

### Captura 1: Docker Compose PS

```powershell
docker compose ps
```

Toma captura mostrando todos los servicios **UP**

### Captura 2: Landing Page

Abre `http://localhost/` y toma captura de pantalla completa

### Captura 3: Frontend Login

Abre `http://localhost/app` y toma captura del formulario de login

### Captura 4: Postman - Login Exitoso

Muestra:
- Request (email + password)
- Response con token JWT
- Logs en consola del backend mostrando "Login exitoso"

### Captura 5: Logs del Backend

```powershell
docker compose logs vetcare-backend --tail=50
```

Muestra logs con:
- Usuarios creados con BCrypt
- Login exitoso
- Generación de token JWT

---

## 🎬 PASO 8: EJECUTAR PRUEBAS UNITARIAS

### 8.1 Ejecutar Tests desde el Contenedor

```powershell
# Opción 1: Ejecutar tests dentro del contenedor
docker compose exec vetcare-backend ./mvnw test

# Opción 2: Ejecutar tests localmente (si tienes Maven)
cd C:\ClinicaVetPro\backend
mvn clean test
```

### 8.2 Captura de Resultados

Toma captura mostrando:
```
Tests run: 15, Failures: 0, Errors: 0, Skipped: 0
```

---

## 🔑 CREDENCIALES DE PRUEBA

### Usuario ADMIN:
```
Email: admin@clinicaveterinaria.com
Password: admin123
Rol: ADMIN
```

### Usuario VETERINARIO:
```
Email: ana.vet@clinicaveterinaria.com
Password: vet123
Rol: VETERINARIO
```

### Usuario CLIENTE (Demo):
```
Email: juan.perez@email.com
Password: 123456
Rol: CLIENTE
Cliente ID: 1 (tiene 3 mascotas)
```

---

## 🛑 PASO 9: DETENER EL SISTEMA

### Cuando termines las pruebas:

```powershell
# Detener servicios (conserva datos)
docker compose stop

# Detener y eliminar contenedores (conserva imágenes)
docker compose down

# Detener y eliminar TODO (incluyendo volúmenes)
docker compose down -v
```

---

## 🔧 COMANDOS ÚTILES

### Ver logs en tiempo real:
```powershell
docker compose logs -f vetcare-backend
```

### Reiniciar un servicio:
```powershell
docker compose restart vetcare-backend
```

### Reconstruir solo un servicio:
```powershell
docker compose up -d --build vetcare-backend
```

### Ver uso de recursos:
```powershell
docker stats
```

### Acceder a la terminal de un contenedor:
```powershell
docker compose exec vetcare-backend sh
```

---

## ❌ SOLUCIÓN DE PROBLEMAS COMUNES

### Problema 1: "Port 8080 is already allocated"

**Solución:**
```powershell
# Ver qué está usando el puerto
netstat -ano | findstr :8080

# Detener el proceso (reemplaza PID)
taskkill /PID 1234 /F

# O cambiar el puerto en docker-compose.yml
ports:
  - "8081:8080"  # Usar 8081 en lugar de 8080
```

### Problema 2: Backend no inicia (AccessDeniedException)

**Solución:**
```powershell
# Limpiar volúmenes
docker compose down -v

# Reconstruir desde cero
docker compose up -d --build --force-recreate
```

### Problema 3: Frontend muestra 404

**Solución:**
```powershell
# Verificar logs de nginx
docker compose logs vetcare-nginx

# Reconstruir frontend
docker compose up -d --build vetcare-frontend
```

### Problema 4: "Cannot connect to Docker daemon"

**Solución:**
1. Abre Docker Desktop
2. Espera a que inicie completamente
3. Verifica con: `docker ps`

---

## 📝 CHECKLIST ANTES DE GRABAR VIDEO

- [ ] Docker Desktop abierto y funcionando (ícono verde)
- [ ] Todos los repositorios clonados en `C:\ClinicaVetPro\`
- [ ] `docker compose ps` muestra todos los servicios UP
- [ ] `http://localhost/` muestra la landing page
- [ ] `http://localhost/app` muestra el login
- [ ] Postman configurado con requests de prueba
- [ ] Credenciales de admin anotadas
- [ ] Postman en ventana dividida con logs de backend
- [ ] OBS/Grabadora de pantalla lista

---

## 🎥 GUION DE GRABACIÓN (RESUMEN)

### Sección 1: Introducción (0:00 - 0:15)
- Presentación del sistema
- Mencionar pruebas unitarias + logs

### Sección 2: Pruebas Unitarias (0:15 - 1:30)
- Ejecutar: `mvn clean test`
- Mostrar resultados: 15 tests passed
- Explicar estrategia de testing

### Sección 3: Demostración de Logs (1:30 - 3:30)
- Postman + Consola lado a lado
- Login exitoso → Ver logs INFO/DEBUG
- Consulta de mascotas → Ver logs de filtro JWT
- Login fallido → Ver logs WARN

### Sección 4: Cierre (3:30 - 3:45)
- Resumen de funcionalidades
- Mencionar seguridad BCrypt + JWT

---

## 📞 CONTACTO Y SOPORTE

Si algo no funciona:

1. Verifica logs: `docker compose logs --tail=100`
2. Verifica estado: `docker compose ps`
3. Reinicia: `docker compose restart`
4. Rebuild: `docker compose up -d --build --force-recreate`

**¡Éxito con tu presentación, Melisa! 🎉**

---

**Fecha:** 2025-01-11  
**Versión:** 1.0.0  
**Sistema:** ClinicaVetPro - Stack Completo Docker  
**Autor:** Equipo ClinicaVetPro

