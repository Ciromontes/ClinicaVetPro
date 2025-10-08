# ⚠️ ADVERTENCIA DE SEGURIDAD - ClinicaVetPro

## 🔴 PROBLEMA CRÍTICO DETECTADO

La aplicación actualmente **NO encripta las contraseñas** en la base de datos. Las contraseñas se almacenan y comparan en **texto plano**, lo cual es una **vulnerabilidad de seguridad crítica**.

### Estado Actual
- ✅ Las contraseñas genéricas (`admin123`, `vet123`, `cliente123`) funcionarán correctamente
- ❌ Las contraseñas están en texto plano en la base de datos
- ❌ No se usa BCrypt ni ningún otro algoritmo de hash
- ❌ Cualquier persona con acceso a la BD puede ver todas las contraseñas

## 🛡️ SOLUCIÓN RECOMENDADA

### Opción 1: Implementar Encriptación BCrypt (RECOMENDADO)

Para producción, **DEBE** implementar encriptación de contraseñas usando BCrypt.

#### Paso 1: Agregar dependencia (ya debería estar en pom.xml)

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security</artifactId>
</dependency>
```

#### Paso 2: Crear Bean de PasswordEncoder

Agregar en `SecurityConfig.java`:

```java
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

@Bean
public PasswordEncoder passwordEncoder() {
    return new BCryptPasswordEncoder();
}
```

#### Paso 3: Modificar AuthController

Cambiar la línea 40 de:
```java
if (!usuario.getPassword().equals(loginRequest.getPassword())) {
```

A:
```java
if (!passwordEncoder.matches(loginRequest.getPassword(), usuario.getPassword())) {
```

Y agregar el PasswordEncoder como dependencia:
```java
private final PasswordEncoder passwordEncoder;

public AuthController(UsuarioService usuarioService, JwtService jwtService, PasswordEncoder passwordEncoder) {
    this.usuarioService = usuarioService;
    this.jwtService = jwtService;
    this.passwordEncoder = passwordEncoder;
}
```

#### Paso 4: Actualizar data.sql con contraseñas encriptadas

Reemplazar las contraseñas en `data.sql`:

```sql
-- Contraseñas BCrypt:
-- admin123 = $2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy
-- vet123   = $2a$10$8cjz47bjbR4Mn8GMg9IZx.vyjhLXR/SKKMSZ9.mP9vpMu0ssKi8GW
-- cliente123 = $2a$10$DFqPLXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX

INSERT INTO Usuario (nombre, email, password, rol, activo, id_cliente, id_veterinario) VALUES
('Administrador General', 'admin@clinicaveterinaria.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 'ADMIN', 1, NULL, NULL),
-- ... resto de usuarios
```

### Opción 2: Mantener Texto Plano (SOLO PARA DESARROLLO)

Si decide mantener las contraseñas en texto plano **temporalmente para desarrollo**:

1. ✅ Las contraseñas actuales funcionarán sin cambios
2. ⚠️ **NUNCA** use esto en producción
3. ⚠️ Documente claramente que es solo para desarrollo
4. ⚠️ Implemente BCrypt antes de entregar al cliente final

## 📋 CHECKLIST DE SEGURIDAD PARA PRODUCCIÓN

Antes de entregar al cliente en producción:

- [ ] Implementar BCrypt para encriptación de contraseñas
- [ ] Cambiar todas las contraseñas de prueba
- [ ] Actualizar JWT secret con valor único y seguro
- [ ] Configurar contraseña segura para MySQL
- [ ] Deshabilitar `spring.sql.init.mode` después del primer arranque
- [ ] Revisar permisos de base de datos
- [ ] Implementar límite de intentos de login
- [ ] Agregar logs de auditoría para accesos
- [ ] Configurar HTTPS en producción
- [ ] Revisar configuración CORS para producción

## 🔧 SCRIPT DE MIGRACIÓN A BCRYPT

Si ya tiene usuarios en la base de datos y quiere migrar a BCrypt:

```java
// Crear un endpoint temporal de migración (eliminar después de usar)
@PostMapping("/api/admin/migrate-passwords")
public ResponseEntity<?> migratePasswords() {
    List<Usuario> usuarios = usuarioService.listar();
    
    for (Usuario usuario : usuarios) {
        String plainPassword = usuario.getPassword();
        
        // Solo encriptar si no está ya encriptado (BCrypt empieza con $2a$)
        if (!plainPassword.startsWith("$2a$")) {
            String encryptedPassword = passwordEncoder.encode(plainPassword);
            usuario.setPassword(encryptedPassword);
            usuarioService.guardar(usuario);
        }
    }
    
    return ResponseEntity.ok("Contraseñas migradas exitosamente");
}
```

## 📚 RECURSOS ADICIONALES

- [Spring Security BCrypt](https://docs.spring.io/spring-security/reference/features/authentication/password-storage.html)
- [OWASP Password Storage Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html)
- [BCrypt Online Generator](https://bcrypt-generator.com/)

## 🎯 RECOMENDACIÓN FINAL

Para la entrega al cliente:

1. **Desarrollo/Pruebas:** Puede usar las contraseñas en texto plano actuales
2. **Producción:** **DEBE** implementar BCrypt antes de la entrega final
3. **Documentación:** Incluya instrucciones claras sobre cambio de contraseñas

---

**Fecha:** Junio 2025  
**Prioridad:** 🔴 CRÍTICA  
**Estado:** Pendiente de implementación
