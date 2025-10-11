# 🐳 Docker - ClinicaVetPro Backend

## 📋 Descripción

Dockerización del backend Spring Boot de ClinicaVetPro con configuración optimizada para producción, incluyendo:
- Multi-stage build para minimizar tamaño de imagen
- Health checks integrados con Spring Boot Actuator
- Configuración para MySQL en red Docker
- Preparado para integrarse con Nginx reverse proxy

---

## 🏗️ Arquitectura Docker

```
┌─────────────────┐
│  Nginx (80)     │ ← Landing Page + Frontend + Reverse Proxy
│                 │
│  /api/* ────────┼──→ vetcare-backend:8080 (Spring Boot)
└─────────────────┘          │
                              ↓
                    ┌─────────────────┐
                    │ MySQL (3306)    │
                    │ vetcare-mysql   │
                    └─────────────────┘

Red: vetcare-network
```

---

## 📦 Archivos Creados

- ✅ `Dockerfile` - Multi-stage build optimizado
- ✅ `.dockerignore` - Optimización del contexto de build
- ✅ `docker-compose.snippet.yml` - Configuración lista para integrar
- ✅ `src/main/resources/application-docker.properties` - Perfil Docker
- ✅ Este README con instrucciones completas

---

## 🚀 Inicio Rápido

### 1️⃣ Construir la imagen Docker

Desde el directorio `ClinicaVetPro/`:

```cmd
docker build -t vetcare-backend:latest .
```

### 2️⃣ Verificar la imagen

```cmd
docker images | findstr vetcare-backend
```

### 3️⃣ Probar localmente (solo backend)

```cmd
docker run -d ^
  --name vetcare-backend-test ^
  -p 8080:8080 ^
  -e SPRING_PROFILES_ACTIVE=default ^
  vetcare-backend:latest
```

### 4️⃣ Verificar health check

```cmd
curl http://localhost:8080/actuator/health
```

**Respuesta esperada:**
```json
{
  "status": "UP"
}
```

### 5️⃣ Detener y limpiar test

```cmd
docker stop vetcare-backend-test
docker rm vetcare-backend-test
```

---

## 🔧 Integración con Docker Compose

### Opción A: Usar el snippet completo

Copia todo el contenido de `docker-compose.snippet.yml` a tu `docker-compose.yml` principal.

### Opción B: Integrar solo el backend

Agrega este bloque a tu `docker-compose.yml` existente:

```yaml
services:
  vetcare-backend:
    build:
      context: ./ClinicaVetPro
      dockerfile: Dockerfile
    image: vetcare-backend:latest
    container_name: vetcare-backend
    restart: unless-stopped
    depends_on:
      vetcare-mysql:
        condition: service_healthy
    environment:
      SPRING_DATASOURCE_URL: jdbc:mysql://vetcare-mysql:3306/clinicavetpro?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
      SPRING_DATASOURCE_USERNAME: vetcare_user
      SPRING_DATASOURCE_PASSWORD: vetcare_password_2024
      SPRING_PROFILES_ACTIVE: docker
      JWT_SECRET: clavesecretamuyseguraylargacon32caracteres123
      JAVA_OPTS: -Xms256m -Xmx512m
    networks:
      - vetcare-network
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8080/actuator/health"]
      interval: 30s
      timeout: 10s
      retries: 5
      start_period: 60s
```

**Nota:** Si no deseas exponer el puerto 8080 al host (más seguro), elimina la sección `ports:` y solo deja que Nginx acceda internamente por la red Docker.

---

## 🌐 Configuración Nginx para Reverse Proxy

Crea el archivo `nginx/conf.d/default.conf`:

```nginx
server {
    listen 80;
    server_name localhost;

    # Landing Page
    location / {
        root /usr/share/nginx/html/landing;
        index index.html;
        try_files $uri $uri/ /index.html;
    }

    # Frontend App
    location /app {
        alias /usr/share/nginx/html/app;
        index index.html;
        try_files $uri $uri/ /app/index.html;
    }

    # API Backend (Proxy a Spring Boot)
    location /api/ {
        proxy_pass http://vetcare-backend:8080/api/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
        
        # Timeouts
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # Actuator health (solo para monitoreo interno)
    location /actuator/health {
        proxy_pass http://vetcare-backend:8080/actuator/health;
        access_log off;
    }

    # Health Check de Nginx
    location /health {
        access_log off;
        return 200 "healthy\n";
        add_header Content-Type text/plain;
    }
}
```

---

## 🎯 Comandos Docker Compose Completos

### Iniciar todos los servicios

```cmd
docker-compose up -d
```

### Ver logs del backend

```cmd
docker-compose logs -f vetcare-backend
```

### Ver estado de salud

```cmd
docker-compose ps
```

### Reiniciar solo el backend

```cmd
docker-compose restart vetcare-backend
```

### Reconstruir después de cambios en código

```cmd
docker-compose build vetcare-backend
docker-compose up -d vetcare-backend
```

### Detener todos los servicios

```cmd
docker-compose down
```

### Detener y eliminar volúmenes (CUIDADO: borra la base de datos)

```cmd
docker-compose down -v
```

---

## 🔍 Verificación Post-Despliegue

### 1. Health Check del Backend

```cmd
curl http://localhost:8080/actuator/health
```

### 2. Health Check a través de Nginx

```cmd
curl http://localhost/api/actuator/health
```

### 3. Test de Login (si el backend está inicializado)

```cmd
curl -X POST http://localhost/api/auth/login ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"admin@clinicaveterinaria.com\",\"password\":\"admin123\"}"
```

### 4. Ver logs en tiempo real

```cmd
docker-compose logs -f vetcare-backend vetcare-mysql vetcare-nginx
```

---

## 📊 Variables de Entorno Disponibles

| Variable | Valor por Defecto | Descripción |
|----------|-------------------|-------------|
| `SPRING_DATASOURCE_URL` | `jdbc:mysql://vetcare-mysql:3306/clinicavetpro` | URL de conexión MySQL |
| `SPRING_DATASOURCE_USERNAME` | `vetcare_user` | Usuario de MySQL |
| `SPRING_DATASOURCE_PASSWORD` | `vetcare_password_2024` | Contraseña de MySQL |
| `SPRING_PROFILES_ACTIVE` | `docker` | Perfil Spring Boot activo |
| `JWT_SECRET` | `clavesecretamuyseguraylargacon32caracteres123` | Secret para tokens JWT |
| `JAVA_OPTS` | `-Xms256m -Xmx512m` | Opciones JVM (memoria) |

**⚠️ IMPORTANTE PRODUCCIÓN:** Cambia `JWT_SECRET` y las contraseñas de MySQL en producción. Usa `.env` file o secrets de Docker.

---

## 🐞 Troubleshooting

### El backend no inicia

**Verificar logs:**
```cmd
docker-compose logs vetcare-backend
```

**Causas comunes:**
1. MySQL no está listo → Esperar 30-60 segundos
2. Puerto 8080 ocupado → `netstat -ano | findstr :8080`
3. Error de conexión DB → Verificar credenciales

### Health check fallando

**Probar manualmente dentro del contenedor:**
```cmd
docker exec -it vetcare-backend curl http://localhost:8080/actuator/health
```

### Nginx no puede conectar al backend

**Verificar que están en la misma red:**
```cmd
docker network inspect vetcare-network
```

**Debe mostrar:** `vetcare-backend` y `vetcare-nginx` en la lista.

### Cambios en código no se reflejan

**Reconstruir imagen:**
```cmd
docker-compose build --no-cache vetcare-backend
docker-compose up -d vetcare-backend
```

---

## 📈 Monitoreo y Logs

### Ver logs históricos

```cmd
docker-compose logs --tail=100 vetcare-backend
```

### Exportar logs a archivo

```cmd
docker-compose logs vetcare-backend > backend-logs.txt
```

### Entrar al contenedor para debugging

```cmd
docker exec -it vetcare-backend sh
```

### Ver métricas de recursos

```cmd
docker stats vetcare-backend
```

---

## 🔒 Consideraciones de Seguridad

✅ **Implementado:**
- Usuario no-root en contenedor
- Health checks configurados
- Variables de entorno para secrets
- Imagen base Alpine (mínima superficie de ataque)

⚠️ **Para Producción:**
1. Usar secrets de Docker o servicios como AWS Secrets Manager
2. Implementar HTTPS con certificados SSL/TLS
3. Configurar firewall y limitar puertos expuestos
4. Usar imagen escaneada por vulnerabilidades
5. Implementar rate limiting en Nginx
6. Rotar `JWT_SECRET` regularmente

---

## 📦 Estructura de Archivos Docker

```
ClinicaVetPro/
├── Dockerfile                          ← Build del backend
├── .dockerignore                       ← Optimización build
├── docker-compose.snippet.yml          ← Configuración completa
├── DOCKER_README.md                    ← Este archivo
└── src/
    └── main/
        └── resources/
            ├── application.properties          ← Config local (H2)
            ├── application-docker.properties   ← Config Docker (MySQL)
            └── application-mysql.properties    ← Config MySQL local
```

---

## 🎓 Endpoints Importantes

| Endpoint | Descripción | Acceso |
|----------|-------------|--------|
| `http://localhost:8080/actuator/health` | Health check directo | Público |
| `http://localhost/api/actuator/health` | Health check via Nginx | Público |
| `http://localhost/api/auth/login` | Login de usuarios | Público |
| `http://localhost/api/mascotas/mias` | Mascotas del usuario | Requiere JWT |
| `http://localhost/api/citas` | Gestión de citas | Requiere JWT |

---

## ✅ Checklist de Integración

- [ ] Dockerfile creado y probado localmente
- [ ] .dockerignore configurado
- [ ] application-docker.properties creado
- [ ] docker-compose.yml integrado con snippet
- [ ] Configuración Nginx creada
- [ ] MySQL configurado con credenciales
- [ ] Health checks funcionando
- [ ] Landing page accesible en `/`
- [ ] Frontend accesible en `/app`
- [ ] API accesible en `/api/*`
- [ ] Tests de login exitosos
- [ ] Logs funcionando correctamente

---

## 🚀 Despliegue en Producción

Para desplegar en un servidor:

1. **Clonar repositorio:**
   ```bash
   git clone <tu-repo>
   cd ClinicaVetPro
   ```

2. **Configurar variables de entorno:**
   ```bash
   cp .env.example .env
   nano .env  # Editar con credenciales reales
   ```

3. **Iniciar servicios:**
   ```bash
   docker-compose up -d
   ```

4. **Verificar:**
   ```bash
   docker-compose ps
   curl http://localhost/health
   ```

---

## 📞 Soporte

Si tienes problemas:
1. Revisa los logs: `docker-compose logs`
2. Verifica el health check: `curl http://localhost:8080/actuator/health`
3. Consulta la sección de Troubleshooting arriba

---

**¡Todo listo para dockerizar el backend! 🎉**

El sistema está preparado para funcionar armoniosamente con:
- 🌐 Landing page (Nginx root `/`)
- 💻 Frontend (Nginx `/app`)
- 🔌 Backend API (Proxy a `/api/*`)
- 🗄️ MySQL (Red Docker interna)

