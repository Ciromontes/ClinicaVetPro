# ClinicaVetPro - Guía de Instalación para el Cliente

## ✨ Inicio Rápido (SIN Instalación de Base de Datos)

**¡La aplicación funciona inmediatamente sin necesidad de instalar MySQL!**

La aplicación usa una base de datos **H2 embebida** por defecto, que se crea automáticamente al iniciar.

## 📋 Requisitos Previos

**Requisitos Mínimos:**
- **Java 17 o superior** - [Descargar Java](https://www.oracle.com/java/technologies/downloads/)
- **Maven 3.6 o superior** (solo para compilar) - [Descargar Maven](https://maven.apache.org/download.cgi)

**Requisitos Opcionales (solo para producción con MySQL):**
- **MySQL 8.0 o superior** - [Descargar MySQL](https://dev.mysql.com/downloads/mysql/)

## 🚀 Instalación Rápida (Modo H2 - Recomendado para Pruebas)

### Paso 1: Compilar el Proyecto

Abra una terminal en la carpeta del proyecto y ejecute:

```bash
mvn clean install
```

### Paso 2: Ejecutar la Aplicación

```bash
mvn spring-boot:run
```

O si prefiere ejecutar el JAR compilado:

```bash
java -jar target/gestion-citas-0.0.1-SNAPSHOT.jar
```

### Paso 3: ¡Listo! Acceder a la Aplicación

La aplicación estará disponible en: **http://localhost:8080**

**Consola H2 Database** (para ver los datos): **http://localhost:8080/h2-console**
- **JDBC URL:** `jdbc:h2:file:./data/clinicavetpro`
- **Usuario:** `sa`
- **Contraseña:** (dejar en blanco)

Los datos se guardan automáticamente en la carpeta `./data/clinicavetpro.mv.db`

---

## 🏢 Instalación para Producción (Modo MySQL)

Si desea usar MySQL en lugar de H2 (recomendado para producción):

### Paso 1: Instalar y Configurar MySQL

Asegúrese de que MySQL esté instalado y en ejecución:

```bash
# En Windows (PowerShell)
Get-Service MySQL*
```

### Paso 2: Ejecutar con Perfil MySQL

```bash
# Opción 1: Usando Maven
mvn spring-boot:run -Dspring-boot.run.arguments=--spring.profiles.active=mysql

# Opción 2: Usando JAR
java -jar target/gestion-citas-0.0.1-SNAPSHOT.jar --spring.profiles.active=mysql
```

### Paso 3: Configurar Credenciales MySQL (Opcional)

Si necesita cambiar las credenciales de MySQL, edite `src/main/resources/application-mysql.properties`:

```properties
spring.datasource.username=root
spring.datasource.password=SU_CONTRASEÑA_MYSQL
```

La base de datos `ClinicaVetPro` se creará automáticamente con todos los datos de prueba.

## 🔐 Credenciales de Prueba

La aplicación viene con usuarios de prueba preconfigurados:

### 👨‍💼 Administrador
- **Email:** admin@clinicaveterinaria.com
- **Contraseña:** admin123
- **Rol:** ADMIN

### 👨‍⚕️ Veterinario
- **Email:** ana.vet@clinicaveterinaria.com
- **Contraseña:** vet123
- **Rol:** VETERINARIO

### 👤 Cliente
- **Email:** ana.garcia@email.com
- **Contraseña:** cliente123
- **Rol:** CLIENTE

## ⚠️ IMPORTANTE - Seguridad

### ⚡ Acciones Obligatorias Después de la Instalación

1. **Cambie TODAS las contraseñas de prueba inmediatamente**
   - Use contraseñas seguras (mínimo 12 caracteres, mayúsculas, minúsculas, números y símbolos)

2. **Actualice el JWT Secret**
   - En `application.properties`, cambie:
   ```properties
   jwt.secret=GENERE_UNA_CLAVE_SECRETA_UNICA_Y_SEGURA_DE_AL_MENOS_32_CARACTERES
   ```

3. **Configure contraseñas seguras para MySQL**
   - No use "root" como contraseña en producción
   - Cree un usuario específico para la aplicación

4. **Elimine o desactive usuarios de prueba innecesarios**
   ```sql
   -- Ejemplo: Desactivar usuario de prueba
   UPDATE Usuario SET activo = 0 WHERE email = 'superadmin@clinicaveterinaria.com';
   ```

5. **Cambie el modo de inicialización SQL después del primer arranque**
   - En `application.properties`, cambie:
   ```properties
   spring.sql.init.mode=never
   ```
   - Esto evitará que los scripts SQL se ejecuten nuevamente

### 🔒 Cambiar Contraseñas

#### Opción 1: Desde la Aplicación
1. Inicie sesión con las credenciales de prueba
2. Vaya a "Perfil" o "Configuración"
3. Use la opción "Cambiar Contraseña"

#### Opción 2: Directamente en la Base de Datos
```sql
-- Las contraseñas deben estar encriptadas con BCrypt
-- Use un generador BCrypt online o la aplicación
UPDATE Usuario 
SET password = '$2a$10$HASH_BCRYPT_AQUI' 
WHERE email = 'admin@clinicaveterinaria.com';
```

## 📊 Estructura de la Base de Datos

La base de datos **ClinicaVetPro** incluye:

### Tablas Principales
- **Cliente** - Información de clientes
- **Veterinario** - Datos de veterinarios
- **Usuario** - Autenticación y autorización
- **Mascota** - Registro de mascotas
- **Cita** - Gestión de citas
- **Tratamiento** - Historial de tratamientos
- **Producto** - Inventario de productos
- **Factura** - Facturación
- **Pago** - Registro de pagos
- **HistoriaClinica** - Historial médico completo

### Características
- ✅ Índices optimizados para consultas rápidas
- ✅ Triggers automáticos para:
  - Creación de historia clínica al registrar mascota
  - Actualización de stock al usar productos
  - Generación automática de números de factura y pago
- ✅ Constraints para integridad de datos
- ✅ Datos de prueba completos para explorar la aplicación

## 🐳 Dockerización (Próximamente)

En una futura versión, la aplicación estará disponible como contenedor Docker para facilitar aún más el despliegue.

## 🔧 Solución de Problemas

### Modo H2 (Por Defecto)

#### Error: "Could not open JDBC Connection"
**Solución:** Verifique que la carpeta `./data` tenga permisos de escritura.

#### No puedo acceder a H2 Console
**Solución:** Verifique que `spring.h2.console.enabled=true` en `application.properties`

#### Quiero borrar todos los datos y empezar de nuevo
**Solución:** Elimine la carpeta `./data` y reinicie la aplicación:
```bash
Remove-Item -Recurse -Force ./data
mvn spring-boot:run
```

### Modo MySQL

#### Error: "Access denied for user 'root'@'localhost'"
**Solución:** Verifique que la contraseña en `application-mysql.properties` sea correcta.

#### Error: "Unknown database 'ClinicaVetPro'"
**Solución:** La base de datos se crea automáticamente. Verifique que MySQL esté corriendo y que el usuario tenga permisos para crear bases de datos.

#### Error: "Table 'Usuario' doesn't exist"
**Solución:** Elimine la base de datos y reinicie la aplicación:
```sql
DROP DATABASE IF EXISTS ClinicaVetPro;
```

### Errores Generales

#### La aplicación no inicia
**Solución:** Verifique los logs en la consola. Errores comunes:
- Puerto 8080 ya en uso (cambie el puerto en `application.properties`)
- Java no está instalado o versión incorrecta
- Permisos de escritura en la carpeta del proyecto

## 📞 Soporte Técnico

Para soporte técnico o consultas, contacte a los desarrolladores:

- **Melissa Carol Ramírez Ortegón**
- **Ciro Montes**

---

## 📝 Notas Adicionales

### Configuración Recomendada para Producción

```properties
# Desactivar inicialización SQL después del primer arranque
spring.sql.init.mode=never

# Desactivar logs de SQL en producción
spring.jpa.show-sql=false
logging.level.org.hibernate.SQL=WARN

# Usar validate en producción (no create o update)
spring.jpa.hibernate.ddl-auto=validate
```

### Backup de Base de Datos

Recomendamos realizar backups periódicos:

```bash
# Backup completo
mysqldump -u root -p ClinicaVetPro > backup_clinicavetpro_$(date +%Y%m%d).sql

# Restaurar backup
mysql -u root -p ClinicaVetPro < backup_clinicavetpro_20250607.sql
```

---

**Versión:** 1.0  
**Fecha de Entrega:** Junio 2025  
**Sistema:** ClinicaVetPro - Sistema de Gestión Veterinaria
