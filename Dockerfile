# =====================================================
# Dockerfile para ClinicaVetPro Backend (Spring Boot)
# Multi-stage build para optimizar el tamaño de la imagen
# =====================================================

# ===== STAGE 1: Build =====
FROM maven:3.9-eclipse-temurin-17-alpine AS builder

# Establecer directorio de trabajo
WORKDIR /build

# Copiar archivos de configuración de Maven
COPY pom.xml .
COPY mvnw .
COPY .mvn .mvn

# Descargar dependencias (cache layer)
RUN mvn dependency:go-offline -B

# Copiar código fuente
COPY src ./src

# Compilar la aplicación (skip tests para build más rápido)
RUN mvn clean package -DskipTests

# Verificar que el JAR se creó correctamente
RUN ls -la /build/target/*.jar

# ===== STAGE 2: Runtime =====
FROM eclipse-temurin:17-jre-alpine

# Metadata
LABEL maintainer="ClinicaVetPro Team"
LABEL description="Backend API REST para Sistema de Gestión Veterinaria"
LABEL version="1.0.0"

# Crear usuario no-root para seguridad
RUN addgroup -S spring && adduser -S spring -G spring

# Crear directorio de la aplicación
WORKDIR /app

# Copiar el JAR desde el stage de build
COPY --from=builder /build/target/*.jar app.jar

# Cambiar permisos
RUN chown spring:spring app.jar

# Instalar curl para healthcheck
RUN apk add --no-cache curl

# Cambiar a usuario no-root
USER spring:spring

# Exponer puerto
EXPOSE 8080

# Variables de entorno por defecto (pueden ser sobrescritas en docker-compose)
ENV SPRING_PROFILES_ACTIVE=docker
ENV JAVA_OPTS="-Xms256m -Xmx512m"

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
  CMD curl -f http://localhost:8080/actuator/health || exit 1

# Punto de entrada
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar /app/app.jar"]

