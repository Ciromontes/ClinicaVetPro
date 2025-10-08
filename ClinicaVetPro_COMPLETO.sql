-- =====================================================
-- SCRIPT COMPLETO: ClinicaVetPro - Base de datos para entrega al cliente
-- Autores: Melissa Carol Ramírez Ortegón, Ciro Montes
-- Fecha: Junio 2025
-- Descripción: Script completo con estructura y datos de prueba
-- =====================================================

-- =====================================================
-- CREAR BASE DE DATOS
-- =====================================================
DROP DATABASE IF EXISTS ClinicaVetPro;
CREATE DATABASE ClinicaVetPro 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE ClinicaVetPro;

-- =====================================================
-- TABLA CLIENTE
-- =====================================================
CREATE TABLE Cliente (
    ID_Cliente INT AUTO_INCREMENT PRIMARY KEY,
    Nombre VARCHAR(50) NOT NULL,
    Apellidos VARCHAR(50) NOT NULL,
    Identificacion VARCHAR(20) UNIQUE NOT NULL,
    Direccion VARCHAR(200) NOT NULL,
    Telefono VARCHAR(15) NOT NULL,
    Correo VARCHAR(100) UNIQUE,
    Fecha_Registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Estado ENUM('Activo', 'Inactivo') DEFAULT 'Activo',
    
    CONSTRAINT chk_telefono CHECK (LENGTH(Telefono) >= 7),
    CONSTRAINT chk_correo CHECK (Correo LIKE '%@%.%')
);

-- =====================================================
-- TABLA VETERINARIO
-- =====================================================
CREATE TABLE Veterinario (
    ID_Veterinario INT AUTO_INCREMENT PRIMARY KEY,
    Nombre VARCHAR(50) NOT NULL,
    Apellidos VARCHAR(50) NOT NULL,
    Identificacion VARCHAR(20) UNIQUE NOT NULL,
    Titulacion VARCHAR(100) NOT NULL,
    Fecha_Titulacion DATE NOT NULL,
    Telefono VARCHAR(15) NOT NULL,
    Correo VARCHAR(100) UNIQUE NOT NULL,
    Especialidad VARCHAR(100),
    Estado ENUM('Activo', 'Inactivo') DEFAULT 'Activo',
    Fecha_Registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_vet_telefono CHECK (LENGTH(Telefono) >= 7),
    CONSTRAINT chk_vet_correo CHECK (Correo LIKE '%@%.%')
);

-- =====================================================
-- TABLA USUARIO (Para autenticación)
-- =====================================================
CREATE TABLE Usuario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    rol ENUM('ADMIN', 'VETERINARIO', 'CLIENTE') NOT NULL,
    activo BOOLEAN DEFAULT TRUE,
    id_cliente INT NULL,
    id_veterinario INT NULL,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (id_cliente) REFERENCES Cliente(ID_Cliente) ON DELETE SET NULL,
    FOREIGN KEY (id_veterinario) REFERENCES Veterinario(ID_Veterinario) ON DELETE SET NULL
);

-- =====================================================
-- TABLA MASCOTA
-- =====================================================
CREATE TABLE Mascota (
    ID_Mascota INT AUTO_INCREMENT PRIMARY KEY,
    Nombre VARCHAR(50) NOT NULL,
    Especie ENUM('Perro', 'Gato', 'Ave', 'Conejo', 'Hamster', 'Reptil', 'Otro') NOT NULL,
    Raza VARCHAR(50),
    Edad INT,
    Peso DECIMAL(5,2),
    Color VARCHAR(50),
    Sexo ENUM('Macho', 'Hembra') NOT NULL,
    Fecha_Registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Estado ENUM('Activo', 'Inactivo', 'Fallecido') DEFAULT 'Activo',
    ID_Cliente INT NOT NULL,
    
    FOREIGN KEY (ID_Cliente) REFERENCES Cliente(ID_Cliente) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_edad CHECK (Edad >= 0 AND Edad <= 50),
    CONSTRAINT chk_peso CHECK (Peso > 0)
);

-- =====================================================
-- TABLA PRODUCTO
-- =====================================================
CREATE TABLE Producto (
    ID_Producto INT AUTO_INCREMENT PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL,
    Descripcion TEXT,
    Categoria ENUM('Medicamento', 'Vacuna', 'Suplemento', 'Material_Medico', 'Alimento') NOT NULL,
    Cantidad_Stock INT NOT NULL DEFAULT 0,
    Stock_Minimo INT NOT NULL DEFAULT 5,
    Precio_Compra DECIMAL(10,2) NOT NULL,
    Precio_Venta DECIMAL(10,2) NOT NULL,
    Fecha_Vencimiento DATE,
    Proveedor VARCHAR(100),
    Estado ENUM('Activo', 'Inactivo', 'Vencido') DEFAULT 'Activo',
    Fecha_Registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_cantidad_stock CHECK (Cantidad_Stock >= 0),
    CONSTRAINT chk_stock_minimo CHECK (Stock_Minimo >= 0),
    CONSTRAINT chk_precio_compra CHECK (Precio_Compra > 0),
    CONSTRAINT chk_precio_venta CHECK (Precio_Venta > 0),
    CONSTRAINT chk_precios CHECK (Precio_Venta >= Precio_Compra)
);

-- =====================================================
-- TABLA CITA
-- =====================================================
CREATE TABLE Cita (
    ID_Cita INT AUTO_INCREMENT PRIMARY KEY,
    Fecha_Cita DATE NOT NULL,
    Hora_Cita TIME NOT NULL,
    Duracion_Minutos INT DEFAULT 30,
    Motivo VARCHAR(200) NOT NULL,
    Estado_Cita ENUM('Programada', 'En_Curso', 'Completada', 'Cancelada', 'No_Asistio') DEFAULT 'Programada',
    Observaciones TEXT,
    Fecha_Registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ID_Mascota INT NOT NULL,
    ID_Veterinario INT NOT NULL,
    
    FOREIGN KEY (ID_Mascota) REFERENCES Mascota(ID_Mascota) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (ID_Veterinario) REFERENCES Veterinario(ID_Veterinario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_duracion CHECK (Duracion_Minutos > 0 AND Duracion_Minutos <= 480),
    UNIQUE KEY unique_vet_datetime (ID_Veterinario, Fecha_Cita, Hora_Cita)
);

-- =====================================================
-- TABLA HISTORIA CLINICA
-- =====================================================
CREATE TABLE HistoriaClinica (
    ID_Historia INT AUTO_INCREMENT PRIMARY KEY,
    Fecha_Creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ID_Mascota INT NOT NULL UNIQUE,
    
    FOREIGN KEY (ID_Mascota) REFERENCES Mascota(ID_Mascota) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- =====================================================
-- TABLA TRATAMIENTO
-- =====================================================
CREATE TABLE Tratamiento (
    ID_Tratamiento INT AUTO_INCREMENT PRIMARY KEY,
    Fecha_Tratamiento DATE NOT NULL,
    Diagnostico TEXT NOT NULL,
    Tratamiento_Aplicado TEXT NOT NULL,
    Notas TEXT,
    Estado_Tratamiento ENUM('En_Curso', 'Completado', 'Suspendido') DEFAULT 'En_Curso',
    Fecha_Registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ID_Cita INT NOT NULL,
    ID_Veterinario INT NOT NULL,
    
    FOREIGN KEY (ID_Cita) REFERENCES Cita(ID_Cita) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (ID_Veterinario) REFERENCES Veterinario(ID_Veterinario) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- =====================================================
-- TABLA TRATAMIENTO_PRODUCTO
-- =====================================================
CREATE TABLE Tratamiento_Producto (
    ID_Tratamiento_Producto INT AUTO_INCREMENT PRIMARY KEY,
    ID_Tratamiento INT NOT NULL,
    ID_Producto INT NOT NULL,
    Cantidad_Utilizada INT NOT NULL DEFAULT 1,
    Dosis VARCHAR(100),
    Frecuencia VARCHAR(100),
    Duracion_Dias INT,
    Fecha_Registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (ID_Tratamiento) REFERENCES Tratamiento(ID_Tratamiento) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (ID_Producto) REFERENCES Producto(ID_Producto) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_cantidad_utilizada CHECK (Cantidad_Utilizada > 0),
    CONSTRAINT chk_duracion_dias CHECK (Duracion_Dias IS NULL OR Duracion_Dias > 0),
    UNIQUE KEY unique_tratamiento_producto (ID_Tratamiento, ID_Producto)
);

-- =====================================================
-- TABLA ENTRADA HISTORIA
-- =====================================================
CREATE TABLE EntradaHistoria (
    ID_Entrada INT AUTO_INCREMENT PRIMARY KEY,
    Fecha_Entrada DATE NOT NULL,
    Descripcion TEXT NOT NULL,
    Observaciones TEXT,
    Peso_Actual DECIMAL(5,2),
    Temperatura DECIMAL(4,2),
    Frecuencia_Cardiaca INT,
    Fecha_Registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ID_Historia INT NOT NULL,
    ID_Veterinario INT,
    ID_Tratamiento INT,
    
    FOREIGN KEY (ID_Historia) REFERENCES HistoriaClinica(ID_Historia) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (ID_Veterinario) REFERENCES Veterinario(ID_Veterinario) ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (ID_Tratamiento) REFERENCES Tratamiento(ID_Tratamiento) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_peso_actual CHECK (Peso_Actual IS NULL OR Peso_Actual > 0),
    CONSTRAINT chk_temperatura CHECK (Temperatura IS NULL OR (Temperatura >= 35.0 AND Temperatura <= 45.0)),
    CONSTRAINT chk_frecuencia_cardiaca CHECK (Frecuencia_Cardiaca IS NULL OR (Frecuencia_Cardiaca >= 60 AND Frecuencia_Cardiaca <= 300))
);

-- =====================================================
-- TABLA FACTURA
-- =====================================================
CREATE TABLE Factura (
    ID_Factura INT AUTO_INCREMENT PRIMARY KEY,
    Numero_Factura VARCHAR(20) UNIQUE NOT NULL,
    Fecha_Factura DATE NOT NULL,
    Subtotal DECIMAL(10,2) NOT NULL,
    IVA DECIMAL(10,2) NOT NULL DEFAULT 0,
    Descuento DECIMAL(10,2) DEFAULT 0,
    Total DECIMAL(10,2) NOT NULL,
    Estado_Factura ENUM('Pendiente', 'Pagada', 'Cancelada', 'Vencida') DEFAULT 'Pendiente',
    Fecha_Vencimiento DATE,
    Notas TEXT,
    Fecha_Registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ID_Cliente INT NOT NULL,
    ID_Tratamiento INT NOT NULL,
    
    FOREIGN KEY (ID_Cliente) REFERENCES Cliente(ID_Cliente) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (ID_Tratamiento) REFERENCES Tratamiento(ID_Tratamiento) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_subtotal CHECK (Subtotal >= 0),
    CONSTRAINT chk_iva CHECK (IVA >= 0),
    CONSTRAINT chk_descuento CHECK (Descuento >= 0),
    CONSTRAINT chk_total CHECK (Total >= 0),
    CONSTRAINT chk_fecha_vencimiento CHECK (Fecha_Vencimiento IS NULL OR Fecha_Vencimiento >= Fecha_Factura)
);

-- =====================================================
-- TABLA PAGO
-- =====================================================
CREATE TABLE Pago (
    ID_Pago INT AUTO_INCREMENT PRIMARY KEY,
    Numero_Pago VARCHAR(20) UNIQUE NOT NULL,
    Fecha_Pago DATE NOT NULL,
    Monto DECIMAL(10,2) NOT NULL,
    Metodo_Pago ENUM('Efectivo', 'Tarjeta_Credito', 'Tarjeta_Debito', 'Transferencia', 'Cheque') NOT NULL,
    Referencia_Pago VARCHAR(50),
    Notas TEXT,
    Estado_Pago ENUM('Procesado', 'Pendiente', 'Rechazado') DEFAULT 'Procesado',
    Fecha_Registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ID_Factura INT NOT NULL,
    
    FOREIGN KEY (ID_Factura) REFERENCES Factura(ID_Factura) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_monto CHECK (Monto > 0)
);

-- =====================================================
-- ÍNDICES
-- =====================================================
CREATE INDEX idx_cliente_identificacion ON Cliente(Identificacion);
CREATE INDEX idx_cliente_nombre ON Cliente(Nombre, Apellidos);
CREATE INDEX idx_mascota_nombre ON Mascota(Nombre);
CREATE INDEX idx_mascota_cliente ON Mascota(ID_Cliente);
CREATE INDEX idx_cita_fecha ON Cita(Fecha_Cita);
CREATE INDEX idx_cita_veterinario ON Cita(ID_Veterinario);
CREATE INDEX idx_producto_nombre ON Producto(Nombre);
CREATE INDEX idx_factura_fecha ON Factura(Fecha_Factura);
CREATE INDEX idx_factura_estado ON Factura(Estado_Factura);
CREATE INDEX idx_usuario_email ON Usuario(email);

-- =====================================================
-- TRIGGERS
-- =====================================================
DELIMITER //

CREATE TRIGGER tr_crear_historia_clinica
AFTER INSERT ON Mascota
FOR EACH ROW
BEGIN
    INSERT INTO HistoriaClinica (ID_Mascota) VALUES (NEW.ID_Mascota);
END //

CREATE TRIGGER tr_actualizar_stock_producto
AFTER INSERT ON Tratamiento_Producto
FOR EACH ROW
BEGIN
    UPDATE Producto 
    SET Cantidad_Stock = Cantidad_Stock - NEW.Cantidad_Utilizada
    WHERE ID_Producto = NEW.ID_Producto;
END //

CREATE TRIGGER tr_generar_numero_factura
BEFORE INSERT ON Factura
FOR EACH ROW
BEGIN
    DECLARE next_num INT;
    SELECT COALESCE(MAX(CAST(SUBSTRING(Numero_Factura, 5) AS UNSIGNED)), 0) + 1 
    INTO next_num FROM Factura WHERE Numero_Factura LIKE 'FAC-%';
    SET NEW.Numero_Factura = CONCAT('FAC-', LPAD(next_num, 6, '0'));
END //

CREATE TRIGGER tr_generar_numero_pago
BEFORE INSERT ON Pago
FOR EACH ROW
BEGIN
    DECLARE next_num INT;
    SELECT COALESCE(MAX(CAST(SUBSTRING(Numero_Pago, 5) AS UNSIGNED)), 0) + 1 
    INTO next_num FROM Pago WHERE Numero_Pago LIKE 'PAG-%';
    SET NEW.Numero_Pago = CONCAT('PAG-', LPAD(next_num, 6, '0'));
END //

DELIMITER ;

-- =====================================================
-- DATOS DE PRUEBA
-- =====================================================

-- Insertar veterinarios
INSERT INTO Veterinario (Nombre, Apellidos, Identificacion, Titulacion, Fecha_Titulacion, Telefono, Correo, Especialidad) VALUES
('Juan Carlos', 'Pérez González', '12345678', 'Médico Veterinario', '2020-12-15', '3001234567', 'juan.perez@veterinaria.com', 'Medicina General'),
('María Elena', 'Rodríguez López', '87654321', 'Médico Veterinario Zootecnista', '2019-06-20', '3007654321', 'maria.rodriguez@veterinaria.com', 'Cirugía'),
('Ana', 'Veterinaria López', '11223344', 'Médico Veterinario', '2021-03-10', '3001112233', 'ana.vet@clinicaveterinaria.com', 'Medicina General');

-- Insertar clientes
INSERT INTO Cliente (Nombre, Apellidos, Identificacion, Direccion, Telefono, Correo) VALUES
('Ana María', 'García Silva', '1020304050', 'Calle 123 #45-67', '3101234567', 'ana.garcia@email.com'),
('Carlos Eduardo', 'Martínez Ruiz', '2030405060', 'Carrera 45 #12-34', '3207654321', 'carlos.martinez@email.com'),
('Pedro', 'Ramírez Torres', '3040506070', 'Calle 50 #20-30', '3151234567', 'pedro.ramirez@email.com'),
('Laura', 'González Méndez', '4050607080', 'Carrera 80 #40-50', '3162345678', 'laura.gonzalez@email.com'),
('Miguel', 'Sánchez Ortiz', '5060708090', 'Diagonal 60 #30-40', '3173456789', 'miguel.sanchez@email.com');

-- Insertar usuarios con contraseñas genéricas
-- IMPORTANTE: Contraseñas en texto plano - CAMBIAR DESPUÉS DE INSTALACIÓN
-- admin123, vet123, cliente123
INSERT INTO Usuario (nombre, email, password, rol, activo, id_cliente, id_veterinario) VALUES
('Administrador General', 'admin@clinicaveterinaria.com', 'admin123', 'ADMIN', 1, NULL, NULL),
('Super Administrador', 'superadmin@clinicaveterinaria.com', 'admin123', 'ADMIN', 1, NULL, NULL),
('Dr. Juan Carlos Pérez', 'juan.perez@veterinaria.com', 'vet123', 'VETERINARIO', 1, NULL, 1),
('Dra. María Elena Rodríguez', 'maria.rodriguez@veterinaria.com', 'vet123', 'VETERINARIO', 1, NULL, 2),
('Dra. Ana Veterinaria', 'ana.vet@clinicaveterinaria.com', 'vet123', 'VETERINARIO', 1, NULL, 3),
('Ana García', 'ana.garcia@email.com', 'cliente123', 'CLIENTE', 1, 1, NULL),
('Carlos Martínez', 'carlos.martinez@email.com', 'cliente123', 'CLIENTE', 1, 2, NULL),
('Pedro Ramírez', 'pedro.ramirez@email.com', 'cliente123', 'CLIENTE', 1, 3, NULL),
('Laura González', 'laura.gonzalez@email.com', 'cliente123', 'CLIENTE', 1, 4, NULL),
('Miguel Sánchez', 'miguel.sanchez@email.com', 'cliente123', 'CLIENTE', 1, 5, NULL);

-- Insertar mascotas
INSERT INTO Mascota (Nombre, Especie, Raza, Edad, Peso, Color, Sexo, ID_Cliente) VALUES
('Firulais', 'Perro', 'Labrador', 3, 5.80, 'Marrón', 'Macho', 1),
('Mimi', 'Gato', 'Siames', 2, 4.50, 'Gris', 'Hembra', 2),
('Luna', 'Perro', 'Golden Retriever', 2, 25.50, 'Dorado', 'Hembra', 1),
('Max', 'Gato', 'Persa', 1, 3.20, 'Blanco', 'Macho', 1),
('Rocky', 'Perro', 'Bulldog', 4, 22.00, 'Café', 'Macho', 2),
('Nala', 'Gato', 'Angora', 3, 4.00, 'Negro', 'Hembra', 2),
('Toby', 'Perro', 'Beagle', 5, 12.50, 'Tricolor', 'Macho', 3),
('Simba', 'Gato', 'Maine Coon', 2, 6.80, 'Atigrado', 'Macho', 3),
('Coco', 'Ave', 'Loro', 1, 0.30, 'Verde', 'Macho', 3),
('Bella', 'Perro', 'Poodle', 3, 8.00, 'Blanco', 'Hembra', 4),
('Misha', 'Gato', 'Bengala', 1, 4.50, 'Moteado', 'Hembra', 4),
('Thor', 'Perro', 'Husky Siberiano', 4, 28.00, 'Blanco y Gris', 'Macho', 5),
('Pelusa', 'Conejo', 'Angora', 1, 1.50, 'Gris', 'Hembra', 5);

-- Insertar citas
INSERT INTO Cita (Fecha_Cita, Hora_Cita, Duracion_Minutos, Motivo, Estado_Cita, Observaciones, ID_Mascota, ID_Veterinario) VALUES
('2025-08-15', '10:30:00', 30, 'Vacunación', 'Programada', 'Paciente nervioso', 1, 2),
('2023-10-15', '10:30:00', 30, 'Consulta general', 'Programada', 'Traer historial médico', 1, 2),
('2025-10-10', '14:00:00', 30, 'Consulta general', 'Programada', NULL, 8, 2),
(CURDATE(), '09:00:00', 30, 'Control de vacunas', 'Completada', NULL, 1, 3),
(CURDATE(), '10:30:00', 30, 'Consulta general', 'Programada', NULL, 3, 3),
(CURDATE(), '14:00:00', 45, 'Revisión post-operatoria', 'Programada', NULL, 5, 3),
('2025-10-01', '09:00:00', 30, 'Control de salud anual', 'Completada', NULL, 3, 1),
('2025-10-02', '10:30:00', 30, 'Vacunación múltiple', 'Completada', NULL, 10, 1),
('2025-10-03', '11:00:00', 30, 'Desparasitación', 'Completada', NULL, 7, 1),
('2025-10-10', '14:00:00', 30, 'Control de peso', 'Programada', NULL, 12, 1),
('2025-09-25', '08:30:00', 120, 'Esterilización', 'Completada', NULL, 2, 2),
('2025-09-28', '09:00:00', 90, 'Extracción dental', 'Completada', NULL, 5, 2),
('2025-10-01', '10:00:00', 60, 'Sutura de herida', 'Completada', NULL, 8, 2),
('2025-10-12', '08:00:00', 180, 'Fractura de pata', 'Programada', NULL, 1, 2),
('2025-09-30', '15:30:00', 30, 'Problemas digestivos', 'Completada', NULL, 4, 3),
('2025-10-02', '16:00:00', 30, 'Infección ocular', 'Completada', NULL, 6, 3),
('2025-10-03', '09:30:00', 45, 'Control post-operatorio', 'Completada', NULL, 2, 3),
('2025-10-11', '11:30:00', 30, 'Revisión de vacunas', 'Programada', NULL, 11, 3),
('2025-10-05', '16:30:00', 30, 'Control de vacunas anual', 'Programada', 'Firulais necesita refuerzo de vacuna múltiple', 1, 1),
('2025-10-06', '16:30:00', 30, 'Control de vacunas anual', 'Completada', 'Firulais necesita refuerzo de vacuna múltiple', 1, 1);

-- Insertar tratamientos
INSERT INTO Tratamiento (Fecha_Tratamiento, Diagnostico, Tratamiento_Aplicado, Notas, Estado_Tratamiento, ID_Cita, ID_Veterinario) VALUES
('2025-09-30', 'Gastritis leve por cambio de alimento', 'Dieta blanda por 3 días y protector gástrico', 'Mejorar progresivamente a alimento regular', 'Completado', 15, 3),
('2025-10-02', 'Conjuntivitis bacteriana', 'Aplicación de colirio antibiótico cada 8 horas', 'Revisión en 5 días para evaluar evolución', 'En_Curso', 16, 3),
('2025-10-03', 'Recuperación post-quirúrgica satisfactoria', 'Control de herida y retiro de puntos', 'Herida cicatrizando adecuadamente', 'Completado', 17, 3),
('2025-09-20', 'Fractura completa de radio derecho por trauma', 'Osteosíntesis con placa y tornillos. Radiografía post-operatoria satisfactoria.', 'Control radiográfico en 4 semanas. Restricción de ejercicio.', 'En_Curso', 14, 2),
('2025-09-25', 'Tumoración subcutánea benigna en hipogastrio', 'Escisión completa de masa con márgenes de seguridad. Hemostasia cuidadosa.', 'Retiro de puntos en 12 días. Monitorear zona quirúrgica.', 'Completado', 11, 2),
('2025-10-01', 'Herida traumática extensa con pérdida de tejido', 'Desbridamiento e injerto de piel de espesor parcial. Terapia de vacío aplicada.', 'Cambios de curación cada 48h. Antibioticoterapia profiláctica.', 'En_Curso', 13, 2);

-- Insertar entradas de historia clínica
INSERT INTO EntradaHistoria (Fecha_Entrada, Descripcion, Observaciones, Peso_Actual, Temperatura, Frecuencia_Cardiaca, ID_Historia, ID_Veterinario, ID_Tratamiento) VALUES
('2025-10-05', 'Control de rutina. Mascota en buen estado general. Vacunación al día.', 'Recomendar desparasitación en 3 meses. Dieta balanceada.', 25.50, 38.30, 120, 1, 1, NULL),
('2025-09-30', 'Consulta por problemas digestivos.', 'Mejoría notable con dieta blanda', 3.20, 38.60, 130, 4, 3, 1),
('2025-10-02', 'Tratamiento para infección ocular.', 'Ojo izquierdo con secreción reducida', 4.00, 38.20, 125, 6, 3, 2),
('2025-10-03', 'Control post-operatorio de esterilización.', 'Herida quirúrgica limpia, sin complicaciones', 4.50, 38.10, 115, 2, 3, 3),
('2025-09-20', 'Cirugía de fractura en pata delantera derecha. Fractura limpia en radio.', 'Paciente estabilizado pre-quirúrgicamente. Procedimiento bajo anestesia general.', 28.50, 37.50, 90, 12, 2, 4),
('2025-09-25', 'Extracción de tumor benigno en región abdominal. Masa de 3cm de diámetro.', 'Biopsia enviada a laboratorio. Sutura intradérmica para mejor cicatrización.', 22.30, 38.20, 110, 5, 2, 5),
('2025-10-01', 'Cirugía reconstructiva por herida profunda en lomo. Injerto de piel autólogo.', 'Zona donante: región lateral. Control estricto de signos vitales post-operatorios.', 6.20, 37.80, 125, 8, 2, 6);

-- Insertar productos
INSERT INTO Producto (Nombre, Descripcion, Categoria, Cantidad_Stock, Stock_Minimo, Precio_Compra, Precio_Venta, Fecha_Vencimiento, Proveedor) VALUES
('Vacuna Triple Felina', 'Vacuna para gatos contra panleucopenia, calicivirus y rinotraqueitis', 'Vacuna', 50, 10, 25.00, 45.00, '2026-12-31', 'LabVet S.A.'),
('Antiparasitario Interno', 'Tabletas para desparasitación interna en perros y gatos', 'Medicamento', 100, 20, 8.50, 15.00, '2027-06-30', 'PetCare Labs'),
('Shampoo Antiséptico', 'Shampoo para problemas dermatológicos en mascotas', 'Material_Medico', 30, 5, 12.00, 22.00, '2028-03-15', 'DermVet'),
('Alimento Premium Puppy', 'Alimento balanceado para cachorros de razas medianas', 'Alimento', 200, 30, 35.00, 60.00, '2026-08-20', 'NutriPet'),
('Suplemento Articular', 'Suplemento para salud articular en perros senior', 'Suplemento', 75, 15, 18.00, 32.00, '2027-11-10', 'JointCare');

-- Insertar tratamiento_producto
INSERT INTO Tratamiento_Producto (ID_Tratamiento, ID_Producto, Cantidad_Utilizada, Dosis, Frecuencia, Duracion_Dias) VALUES
(2, 2, 1, '1 tableta', 'Cada 24 horas', 5),
(4, 1, 1, '1 dosis', 'Una sola aplicación', NULL),
(5, 3, 1, 'Aplicación tópica', 'Cada 3 días', 14);

-- Insertar facturas
INSERT INTO Factura (Fecha_Factura, Subtotal, IVA, Descuento, Total, Estado_Factura, Fecha_Vencimiento, ID_Cliente, ID_Tratamiento) VALUES
('2025-10-05', 150.00, 28.50, 0.00, 178.50, 'Pagada', '2025-10-20', 1, 1),
('2025-10-06', 320.00, 60.80, 20.00, 360.80, 'Pendiente', '2025-10-26', 2, 4),
('2025-10-07', 85.00, 16.15, 0.00, 101.15, 'Pagada', '2025-10-27', 3, 2);

-- Insertar pagos
INSERT INTO Pago (Fecha_Pago, Monto, Metodo_Pago, Referencia_Pago, Estado_Pago, ID_Factura) VALUES
('2025-10-05', 178.50, 'Tarjeta_Credito', 'TXN-001234', 'Procesado', 1),
('2025-10-07', 101.15, 'Efectivo', 'EF-005678', 'Procesado', 3);

-- =====================================================
-- FIN DEL SCRIPT
-- =====================================================

SELECT '✅ Base de datos ClinicaVetPro creada exitosamente!' AS Mensaje;
SELECT '' AS Separador;
SELECT '📋 CREDENCIALES DE PRUEBA:' AS Info;
SELECT 'Admin: admin@clinicaveterinaria.com / admin123' AS Credenciales;
SELECT 'Veterinario: ana.vet@clinicaveterinaria.com / vet123' AS Credenciales;
SELECT 'Cliente: ana.garcia@email.com / cliente123' AS Credenciales;
SELECT '' AS Separador;
SELECT '⚠️  IMPORTANTE: Cambie las contraseñas después de la instalación' AS Advertencia;
