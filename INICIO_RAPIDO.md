# 🚀 Inicio Rápido - ClinicaVetPro

## ✨ ¡Sin Instalación de Base de Datos Requerida!

La aplicación ahora usa **H2 Database embebida** por defecto. No necesita instalar MySQL para comenzar.

## 📦 Requisitos

- **Java 17 o superior**
- **Maven 3.6 o superior**

## ⚡ Ejecutar en 3 Pasos

### 1. Compilar

```bash
mvn clean install
```

### 2. Ejecutar

```bash
mvn spring-boot:run
```

### 3. Acceder

Abra su navegador en: **http://localhost:8080**

## 🎯 Credenciales de Prueba

**Administrador:**
- Email: `admin@clinicaveterinaria.com`
- Contraseña: `admin123`

**Veterinario:**
- Email: `ana.vet@clinicaveterinaria.com`
- Contraseña: `vet123`

**Cliente:**
- Email: `ana.garcia@email.com`
- Contraseña: `cliente123`

## 🗄️ Consola H2 Database

Para ver los datos directamente en la base de datos:

**URL:** http://localhost:8080/h2-console

**Configuración de conexión:**
- **JDBC URL:** `jdbc:h2:file:./data/clinicavetpro`
- **Usuario:** `sa`
- **Contraseña:** (dejar en blanco)

## 📊 Datos Persistentes

Los datos se guardan automáticamente en: `./data/clinicavetpro.mv.db`

Para reiniciar con datos limpios:
```bash
Remove-Item -Recurse -Force ./data
mvn spring-boot:run
```

## 🏢 Modo Producción (MySQL)

Para usar MySQL en lugar de H2:

```bash
mvn spring-boot:run -Dspring-boot.run.arguments=--spring.profiles.active=mysql
```

**Nota:** Requiere MySQL instalado y configurado en `application-mysql.properties`

## 📖 Documentación Completa

Ver `README_INSTALACION.md` para instrucciones detalladas.

---

**¡Listo para usar!** 🎉
