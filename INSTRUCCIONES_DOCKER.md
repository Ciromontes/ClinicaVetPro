# 🚀 Instrucciones Rápidas - Docker Backend

## ✅ Archivos Creados

1. **Dockerfile** - Build optimizado del backend
2. **.dockerignore** - Optimización del contexto
3. **docker-compose.snippet.yml** - Configuración completa
4. **application-docker.properties** - Perfil MySQL para Docker
5. **.env.example** - Variables de entorno
6. **nginx-example.conf** - Configuración Nginx
7. **DOCKER_README.md** - Documentación completa

---

## 🎯 Ejecución en 3 Pasos

### Paso 1: Construir la imagen

```cmd
cd D:\CopiaF\AnalisisYDesarrolloDeSoftware\Proyectos\windsfur\ClinicaVetPro\ClinicaVetPro
docker build -t vetcare-backend:latest .
```

### Paso 2: Probar el backend solo (sin MySQL, usa H2)

```cmd
docker run -d --name vetcare-backend-test -p 8080:8080 -e SPRING_PROFILES_ACTIVE=default vetcare-backend:latest
```

### Paso 3: Verificar que funciona

```cmd
curl http://localhost:8080/actuator/health
```

**Resultado esperado:**
```json
{"status":"UP"}
```

### Detener test

```cmd
docker stop vetcare-backend-test
docker rm vetcare-backend-test
```

---

## 🌐 Integración con Landing y Frontend

### Estructura completa con docker-compose.yml

```yaml
version: '3.8'

networks:
  vetcare-network:
    driver: bridge

services:
  # MySQL
  vetcare-mysql:
    image: mysql:8.0
    container_name: vetcare-mysql
    environment:
      MYSQL_ROOT_PASSWORD: root_password_2024
      MYSQL_DATABASE: clinicavetpro
      MYSQL_USER: vetcare_user
      MYSQL_PASSWORD: vetcare_password_2024
    ports:
      - "3306:3306"
    volumes:
      - mysql_data:/var/lib/mysql
    networks:
      - vetcare-network
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost"]
      interval: 10s
      timeout: 5s
      retries: 5

  # Backend Spring Boot
  vetcare-backend:
    build:
      context: ./ClinicaVetPro
      dockerfile: Dockerfile
    image: vetcare-backend:latest
    container_name: vetcare-backend
    depends_on:
      vetcare-mysql:
        condition: service_healthy
    environment:
      SPRING_DATASOURCE_URL: jdbc:mysql://vetcare-mysql:3306/clinicavetpro?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
      SPRING_DATASOURCE_USERNAME: vetcare_user
      SPRING_DATASOURCE_PASSWORD: vetcare_password_2024
      SPRING_PROFILES_ACTIVE: docker
      JWT_SECRET: clavesecretamuyseguraylargacon32caracteres123
    ports:
      - "8080:8080"
    networks:
      - vetcare-network
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8080/actuator/health"]
      interval: 30s
      timeout: 10s
      retries: 5
      start_period: 60s

  # Nginx (Landing + Frontend + Proxy API)
  vetcare-nginx:
    image: nginx:alpine
    container_name: vetcare-nginx
    depends_on:
      - vetcare-backend
    ports:
      - "80:80"
    volumes:
      - ./nginx/conf.d/default.conf:/etc/nginx/conf.d/default.conf:ro
      - ./landing-page:/usr/share/nginx/html/landing:ro
      - ./frontend/dist:/usr/share/nginx/html/app:ro
    networks:
      - vetcare-network

volumes:
  mysql_data:
```

### Iniciar todo

```cmd
docker-compose up -d
```

### Verificar

```cmd
docker-compose ps
docker-compose logs -f vetcare-backend
curl http://localhost/api/actuator/health
```

---

## 🔧 Configuración Nginx

Crear archivo `nginx/conf.d/default.conf`:

```nginx
server {
    listen 80;
    server_name localhost;

    # Landing
    location / {
        root /usr/share/nginx/html/landing;
        index index.html;
        try_files $uri $uri/ /index.html;
    }

    # Frontend
    location /app {
        alias /usr/share/nginx/html/app;
        index index.html;
        try_files $uri $uri/ /app/index.html;
    }

    # API Backend
    location /api/ {
        proxy_pass http://vetcare-backend:8080/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

---

## 📋 Checklist de Verificación

- [ ] Imagen construida: `docker images | findstr vetcare-backend`
- [ ] Backend inicia: `docker run -d -p 8080:8080 vetcare-backend:latest`
- [ ] Health check OK: `curl http://localhost:8080/actuator/health`
- [ ] MySQL conectado en Docker Compose
- [ ] Nginx proxy funciona: `curl http://localhost/api/actuator/health`
- [ ] Landing accesible: `http://localhost/`
- [ ] Frontend accesible: `http://localhost/app`

---

## 🎬 Para Melisa: Pruebas con Docker

### Opción 1: Backend con H2 (sin Docker Compose)

```cmd
docker run -d --name vetcare-test -p 8080:8080 -e SPRING_PROFILES_ACTIVE=default vetcare-backend:latest
```

Luego seguir el guion normal de GUION_PRUEBAS_MELISA.md

### Opción 2: Stack completo con MySQL

```cmd
docker-compose up -d
```

Esperar 60 segundos y usar:
- API: `http://localhost/api/auth/login`
- Frontend: `http://localhost/app`
- Landing: `http://localhost/`

---

## ⚠️ Notas Importantes

1. **Puerto 8080**: Si está ocupado, detén la aplicación local antes de Docker
2. **Primera ejecución**: MySQL tarda ~30 segundos en inicializar
3. **Health checks**: El backend puede tardar 60 segundos en estar "healthy"
4. **Logs**: Usa `docker-compose logs -f` para debugging

---

## 📞 Comandos Útiles

```cmd
# Ver logs
docker-compose logs -f vetcare-backend

# Reiniciar backend
docker-compose restart vetcare-backend

# Reconstruir después de cambios
docker-compose build vetcare-backend
docker-compose up -d vetcare-backend

# Detener todo
docker-compose down

# Detener y limpiar volúmenes (BORRA LA BD)
docker-compose down -v
```

---

**¡Sistema dockerizado y listo para producción! 🎉**

