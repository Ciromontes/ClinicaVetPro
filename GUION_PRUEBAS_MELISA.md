# 🎬 Guion para Video: Pruebas Unitarias + Demostración de Logs
**Participante:** Melisa (en representación del equipo)

---

## 📋 PREPARACIÓN PREVIA

### 1️⃣ Verificar que la aplicación esté detenida
- Si está corriendo, detenerla con `Ctrl+C`

### 2️⃣ Limpiar la base de datos H2 (IMPORTANTE)

**Opción A - Si la base de datos existe (ejecuciones posteriores):**
```cmd
del data\clinicavetpro.mv.db
```

**Opción B - Si es la primera vez o el archivo no existe:**
```cmd
if exist data\clinicavetpro.mv.db del data\clinicavetpro.mv.db
```

**Opción C - Comando seguro que funciona siempre (RECOMENDADO):**
```powershell
Remove-Item -Path "data\clinicavetpro.mv.db" -ErrorAction SilentlyContinue
```

✅ **Nota:** Si recibes un error "No se encuentra la ruta de acceso", es normal. Significa que la base de datos no existe y se creará limpia automáticamente. ¡Puedes continuar sin problema!

### 3️⃣ Iniciar la aplicación

⚠️ **IMPORTANTE:** Asegúrate de haber detenido cualquier ejecución previa con `Ctrl+C` antes de iniciar nuevamente.

```cmd
mvn spring-boot:run
```

**Esperar a ver estos logs de inicialización:**
```
🔧 Inicializando usuarios de prueba para H2 Database...
✅ Usuario ADMIN creado: admin@clinicaveterinaria.com
✅ Usuario VETERINARIO creado: ana.vet@clinicaveterinaria.com
✅ Usuario CLIENTE creado: ana.garcia@email.com
🔎 Usuario de demo no encontrado. Creando cliente y usuario de demo: juan.perez@email.com
✅ Cliente creado para demo: juan.perez@email.com (ID=X)
✅ Usuario DEMO creado: juan.perez@email.com (cliente ID=X)
✅ 3 mascotas creadas para el cliente de demo (juan.perez@email.com).
```

✅ **Confirmación:** Si ves estos mensajes, el usuario Juan Pérez está creado con 3 mascotas y contraseña correctamente codificada (BCrypt). ¡Puedes continuar con las pruebas!

---

## 📌 Introducción (00:00 - 00:15)
**Melisa:** "¡Hola a todos! Hoy les mostraremos dos aspectos clave de nuestro sistema de gestión para la clínica veterinaria: primero, las pruebas unitarias que garantizan la calidad del código, y luego, cómo nuestro sistema de logs rastrea cada operación. Empecemos con las pruebas unitarias."

---

## 🧪 Pruebas Unitarias (00:15 - 01:30)

### 1. Estrategia (00:15 - 00:35)
**Melisa:** "En nuestro equipo, decidimos enfocarnos en probar solo las capas críticas del sistema:
- **Services:** Donde está la lógica de negocio.
- **Controllers:** Que exponen los endpoints REST.

No probamos los Repositories porque Spring Data JPA ya los cubre, ni los modelos, que son POJOs simples. Con esto, logramos un 75% de cobertura en el código crítico."

### 2. Demostración (00:36 - 00:55)
**Melisa:** "Ahora, ejecutaremos las pruebas desde la terminal para que vean los resultados. Usamos el comando `mvn clean test`."

**Acción:** Abrir una **nueva terminal** (sin detener la aplicación) y ejecutar:
```cmd
mvn clean test
```

**Melisa (mientras se ejecutan las pruebas):** "Este comando ejecuta 15 pruebas unitarias que validan funcionalidades como:
- Listar, buscar, guardar y eliminar citas.
- Autenticación de usuarios.
- Casos de error, como usuarios inexistentes."

### 3. Resultados (00:56 - 01:20)
**Melisa (señalando la terminal):** "Como pueden ver, todas las pruebas pasan exitosamente. Usamos:
- **Mockito** para simular dependencias.
- **JUnit 5** para las aserciones.

Cada prueba sigue la estructura AAA (Arrange-Act-Assert), lo que hace el código fácil de entender y mantener."

**Acción:** Mostrar pantalla con el resultado verde en la terminal:
```
[INFO] Tests run: 15, Failures: 0, Errors: 0, Skipped: 0
[INFO] BUILD SUCCESS
```

### 4. Conclusión (01:21 - 01:30)
**Melisa:** "Con esta estrategia, logramos confianza en el código sin sobrecargar el proyecto con pruebas innecesarias. Esto facilita el mantenimiento futuro y nos permite detectar errores rápidamente. Ahora, pasemos a la demostración de logs."

---

## 🔍 Demostración de Logs (01:30 - 03:30)

### 1. Introducción a los Logs (01:30 - 01:45)
**Melisa:** "Ahora les mostraré cómo nuestro sistema de logs rastrea cada operación en la clínica. Veremos tres casos prácticos: un login exitoso, la consulta de mascotas y un error controlado."

**Acción:** Mostrar pantalla dividida:
- **Izquierda:** Postman
- **Derecha:** Consola de Spring Boot (donde se ejecutó `mvn spring-boot:run`)

---

### 2. Caso 1: Login Exitoso (01:45 - 02:15)

**Melisa:** "Primero, autenticaremos a un usuario. En Postman, enviaré un POST a `/api/auth/login` con el email de Juan Pérez."

#### Acciones en Postman:
1. **Método:** `POST`
2. **URL:** `http://localhost:8080/api/auth/login`
3. **Body (raw - JSON):**
```json
{
  "email": "juan.perez@email.com",
  "password": "123456"
}
```
4. **Hacer clic en Send**

#### Logs esperados en la consola:
```
INFO  AuthController - Intento de login para email: juan.perez@email.com
DEBUG JwtService - Generando token para usuario: juan.perez@email.com
DEBUG JwtService - Token generado exitosamente para: juan.perez@email.com
INFO  AuthController - Login exitoso - Usuario: juan.perez@email.com | Rol: CLIENTE
```

**Melisa:** "Observen:
- **INFO** registra el intento de login.
- **DEBUG** muestra la generación del token.
- **INFO** confirma el éxito y el rol del usuario."

#### Respuesta esperada en Postman (Status 200):
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "rol": "CLIENTE"
}
```

**✅ IMPORTANTE:** Copiar el valor de `token` para el siguiente paso.

---

### 3. Caso 2: Consulta de Mascotas (02:15 - 02:45)

**Melisa:** "Ahora, usaremos el token para consultar las mascotas de Juan. Lo configuramos como Bearer Token en Postman."

#### Acciones en Postman:
1. **Método:** `GET`
2. **URL:** `http://localhost:8080/api/mascotas/mias`
3. **Configurar Authorization:**
   - Click en pestaña **Authorization**
   - **Type:** Bearer Token
   - **Token:** Pegar el token copiado del paso anterior
4. **Hacer clic en Send**

#### Logs esperados en la consola:
```
DEBUG JwtAuthenticationFilter - 🔍 Filtro JWT - Procesando: GET /api/mascotas/mias
DEBUG JwtAuthenticationFilter - 🔑 Token recibido: eyJhbGciOi...
DEBUG JwtAuthenticationFilter - 👤 Usuario autenticado: juan.perez@email.com | Rol: CLIENTE
DEBUG JwtAuthenticationFilter - ✅ Usuario válido y activo: juan.perez@email.com
INFO  JwtAuthenticationFilter - 🔓 Autenticación exitosa: juan.perez@email.com accediendo a GET /api/mascotas/mias
INFO  MascotaController - GET /api/mascotas/mias - Usuario: juan.perez@email.com
DEBUG MascotaServiceImpl - Servicio: Buscando mascotas del usuario: juan.perez@email.com
DEBUG MascotaServiceImpl - Buscando mascotas para cliente ID: [ID]
INFO  MascotaServiceImpl - Servicio: 3 mascotas encontradas para usuario juan.perez@email.com
INFO  MascotaController - Mascotas del usuario juan.perez@email.com: 3 encontradas
```

**Melisa:** "Aquí vemos:
- El **filtro JWT** valida el token.
- El **controller** registra la petición.
- El **service** busca las mascotas en la base de datos.
- Finalmente, se confirma que se encontraron **3 mascotas**."

#### Respuesta esperada en Postman (Status 200):
```json
[
  {
    "idMascota": 1,
    "nombre": "Buddy",
    "especie": "Perro",
    "raza": "Beagle",
    "edad": 2,
    "peso": 10.00,
    "color": "Tricolor",
    "sexo": "Macho"
  },
  {
    "idMascota": 2,
    "nombre": "Nemo",
    "especie": "Otro",
    "raza": "Goldfish",
    "edad": 1,
    "peso": 0.20,
    "color": "Naranja",
    "sexo": "Macho"
  },
  {
    "idMascota": 3,
    "nombre": "Kira",
    "especie": "Gato",
    "raza": "Siames",
    "edad": 3,
    "peso": 4.00,
    "color": "Blanco",
    "sexo": "Hembra"
  }
]
```

---

### 4. Caso 3: Error Controlado (02:45 - 03:15)

**Melisa:** "Finalmente, probaremos un error controlado: credenciales incorrectas."

#### Acciones en Postman:
1. **Método:** `POST`
2. **URL:** `http://localhost:8080/api/auth/login`
3. **Body (raw - JSON):**
```json
{
  "email": "juan.perez@email.com",
  "password": "wrongpassword"
}
```
4. **Hacer clic en Send**

#### Logs esperados en la consola:
```
INFO  AuthController - Intento de login para email: juan.perez@email.com
WARN  AuthController - Login fallido - Contraseña incorrecta para: juan.perez@email.com
```

**Melisa:** "El sistema:
- Registra el intento con **INFO**.
- Genera un **WARN** para alertar del fallo, sin exponer detalles sensibles.
- Esto es clave para la **seguridad y auditoría**."

#### Respuesta esperada en Postman (Status 401):
```
Credenciales inválidas
```

---

### 5. Cierre (03:15 - 03:30)

**Melisa:** "Así funciona nuestro sistema:
- **Pruebas unitarias** para garantizar la calidad del código.
- **Logs** para rastrear operaciones y errores de forma eficiente.

Todo esto nos permite mantener un sistema **confiable, seguro y fácil de mantener**. ¡Gracias por su atención!"

---

## 📝 Notas para Melisa

### Antes de grabar:
1. ✅ Eliminar base de datos: `del data\clinicavetpro.mv.db`
2. ✅ Iniciar aplicación: `mvn spring-boot:run`
3. ✅ Verificar logs de inicialización (usuario Juan Pérez creado)
4. ✅ Abrir Postman
5. ✅ Abrir terminal adicional para `mvn clean test`

### Durante la grabación:
- **Tono:** Natural y cercano, como si explicaras a un compañero
- **Ritmo:** Pausas breves entre acciones y explicaciones
- **Enfoque:** Destacar cómo las pruebas y logs mejoran la calidad y seguridad

### Verificación final:
- ✅ Todas las pruebas unitarias pasan (verde)
- ✅ Login exitoso retorna token
- ✅ Consulta de mascotas retorna 3 mascotas
- ✅ Login con contraseña incorrecta retorna 401
- ✅ Logs aparecen en la consola como se espera

---

## 🚀 Comandos Git para subir cambios

Después de verificar que todo funciona correctamente:

```cmd
git add .
git commit -m "feat: Agregar usuario demo Juan Pérez con 3 mascotas y logs completos para video de pruebas"
git push origin main
```

Si necesitas crear una rama específica:
```cmd
git checkout -b feature/demo-usuario-juan-perez
git add .
git commit -m "feat: Agregar usuario demo Juan Pérez con 3 mascotas y logs completos para video de pruebas"
git push origin feature/demo-usuario-juan-perez
```

---

## ✅ Checklist Final

- [ ] Base de datos H2 eliminada antes de iniciar
- [ ] Aplicación iniciada correctamente
- [ ] Usuario `juan.perez@email.com` creado con 3 mascotas (verificar en logs)
- [ ] Pruebas unitarias ejecutadas exitosamente (15/15 passed)
- [ ] Login exitoso funciona y retorna token
- [ ] Consulta de mascotas funciona con token
- [ ] Login fallido muestra logs de error correctos
- [ ] Todos los logs aparecen como se espera en el guion
- [ ] Cambios subidos a Git

---

**¡Todo listo para grabar el video exitosamente! 🎥✨**
