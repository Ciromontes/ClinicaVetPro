# =====================================================
# Dockerfile para ClinicaVetPro Backend (Spring Boot)
# Multi-stage build optimizado para evitar timeouts
# =====================================================

# ===== STAGE 1: Build =====
FROM maven:3.9-eclipse-temurin-17-alpine AS builder

# Configurar Maven para descargas más rápidas
ENV MAVEN_OPTS="-XX:+TieredCompilation -XX:TieredStopAtLevel=1"

# Establecer directorio de trabajo
WORKDIR /build

# Copiar SOLO pom.xml primero (mejor cache)
COPY pom.xml .

# Descargar dependencias (se cachea si pom.xml no cambia)
RUN mvn dependency:go-offline -B --no-transfer-progress || mvn dependency:resolve

# Ahora copiar el código fuente
COPY src ./src

# Compilar con menos verbosidad
RUN mvn clean package -DskipTests --no-transfer-progress -q

# Verificar JAR
RUN ls -lh /build/target/*.jar

# ===== STAGE 2: Runtime =====
FROM eclipse-temurin:17-jre-alpine

# Metadata
LABEL maintainer="ClinicaVetPro Team"
LABEL description="Backend API REST para Sistema de Gestión Veterinaria"
LABEL version="1.0.0"

# Instalar dependencias en una sola capa
RUN apk add --no-cache curl wget && \
    addgroup -g 1000 -S spring && \
    adduser -u 1000 -S spring -G spring && \
    mkdir -p /app /app/data && \
    chown -R spring:spring /app

# Cambiar a directorio de trabajo
WORKDIR /app

# Copiar JAR desde builder
COPY --from=builder --chown=spring:spring /build/target/*.jar app.jar

# Usuario no-root
USER spring:spring

# Exponer puerto
EXPOSE 8080

# Variables de entorno por defecto
ENV SPRING_PROFILES_ACTIVE=default
ENV JAVA_OPTS="-Xms256m -Xmx512m -Djava.security.egd=file:/dev/./urandom"

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:8080/actuator/health || exit 1

# Punto de entrada
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar /app/app.jar"]
