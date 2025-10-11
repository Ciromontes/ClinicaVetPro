-- =====================================================
-- DATOS DE PRUEBA - ClinicaVetPro
-- Autores: Melissa Carol Ramírez Ortegón, Ciro Montes
-- Fecha: Junio 2025
-- =====================================================

-- NOTA: Spring Boot ya está conectado a ClinicaVetPro, no usar USE

-- =====================================================
-- INSERTAR VETERINARIOS
-- =====================================================
INSERT INTO Veterinario (Nombre, Apellidos, Identificacion, Titulacion, Fecha_Titulacion, Telefono, Correo, Especialidad) VALUES
('Juan Carlos', 'Pérez González', '12345678', 'Médico Veterinario', '2020-12-15', '3001234567', 'juan.perez@veterinaria.com', 'Medicina General'),
('María Elena', 'Rodríguez López', '87654321', 'Médico Veterinario Zootecnista', '2019-06-20', '3007654321', 'maria.rodriguez@veterinaria.com', 'Cirugía'),
('Ana', 'Veterinaria López', '11223344', 'Médico Veterinario', '2021-03-10', '3001112233', 'ana.vet@clinicaveterinaria.com', 'Medicina General');

-- =====================================================
-- INSERTAR CLIENTES
-- =====================================================
INSERT INTO Cliente (Nombre, Apellidos, Identificacion, Direccion, Telefono, Correo) VALUES
('Ana María', 'García Silva', '1020304050', 'Calle 123 #45-67', '3101234567', 'ana.garcia@email.com'),
('Carlos Eduardo', 'Martínez Ruiz', '2030405060', 'Carrera 45 #12-34', '3207654321', 'carlos.martinez@email.com'),
('Pedro', 'Ramírez Torres', '3040506070', 'Calle 50 #20-30', '3151234567', 'pedro.ramirez@email.com'),
('Laura', 'González Méndez', '4050607080', 'Carrera 80 #40-50', '3162345678', 'laura.gonzalez@email.com'),
('Miguel', 'Sánchez Ortiz', '5060708090', 'Diagonal 60 #30-40', '3173456789', 'miguel.sanchez@email.com'),
('Juan', 'Pérez', '6070809010', 'Calle Demo 1 #1-01', '3109998888', 'juan.perez@email.com');

-- =====================================================
-- INSERTAR USUARIOS CON CONTRASEÑAS GENÉRICAS
-- Contraseñas: admin123, vet123, cliente123
-- =====================================================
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
('Miguel Sánchez', 'miguel.sanchez@email.com', 'cliente123', 'CLIENTE', 1, 5, NULL),
('Juan Pérez', 'juan.perez@email.com', '123456', 'CLIENTE', 1, 6, NULL);

-- CORRECCIÓN: Asegurar que el usuario de demo se inserte en la tabla correcta según la entidad (@Table(name = "usuario"))
-- Nota: la entidad Usuario usa nombre de tabla `usuario` y columnas id_cliente, id_veterinario
INSERT INTO usuario (nombre, email, password, rol, activo, id_cliente, id_veterinario) VALUES
('Juan Pérez', 'juan.perez@email.com', '123456', 'CLIENTE', TRUE, (SELECT id FROM Cliente WHERE Correo = 'juan.perez@email.com' LIMIT 1), NULL);

-- =====================================================
-- INSERTAR MASCOTAS
-- =====================================================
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
('Pelusa', 'Conejo', 'Angora', 1, 1.50, 'Gris', 'Hembra', 5),
('Buddy', 'Perro', 'Beagle', 2, 10.00, 'Tricolor', 'Macho', (SELECT MAX(id) FROM Cliente)),
('Nemo', 'Pez', 'Goldfish', 1, 0.20, 'Naranja', 'Macho', (SELECT MAX(id) FROM Cliente)),
('Kira', 'Gato', 'Siames', 3, 4.00, 'Blanco', 'Hembra', (SELECT MAX(id) FROM Cliente));

-- =====================================================
-- INSERTAR CITAS
-- =====================================================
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

-- =====================================================
-- INSERTAR TRATAMIENTOS
-- =====================================================
INSERT INTO Tratamiento (Fecha_Tratamiento, Diagnostico, Tratamiento_Aplicado, Notas, Estado_Tratamiento, ID_Cita, ID_Veterinario) VALUES
('2025-09-30', 'Gastritis leve por cambio de alimento', 'Dieta blanda por 3 días y protector gástrico', 'Mejorar progresivamente a alimento regular', 'Completado', 15, 3),
('2025-10-02', 'Conjuntivitis bacteriana', 'Aplicación de colirio antibiótico cada 8 horas', 'Revisión en 5 días para evaluar evolución', 'En_Curso', 16, 3),
('2025-10-03', 'Recuperación post-quirúrgica satisfactoria', 'Control de herida y retiro de puntos', 'Herida cicatrizando adecuadamente', 'Completado', 17, 3),
('2025-09-20', 'Fractura completa de radio derecho por trauma', 'Osteosíntesis con placa y tornillos. Radiografía post-operatoria satisfactoria.', 'Control radiográfico en 4 semanas. Restricción de ejercicio.', 'En_Curso', 14, 2),
('2025-09-25', 'Tumoración subcutánea benigna en hipogastrio', 'Escisión completa de masa con márgenes de seguridad. Hemostasia cuidadosa.', 'Retiro de puntos en 12 días. Monitorear zona quirúrgica.', 'Completado', 11, 2),
('2025-10-01', 'Herida traumática extensa con pérdida de tejido', 'Desbridamiento e injerto de piel de espesor parcial. Terapia de vacío aplicada.', 'Cambios de curación cada 48h. Antibioticoterapia profiláctica.', 'En_Curso', 13, 2);

-- =====================================================
-- INSERTAR ENTRADAS DE HISTORIA CLÍNICA
-- =====================================================
INSERT INTO EntradaHistoria (Fecha_Entrada, Descripcion, Observaciones, Peso_Actual, Temperatura, Frecuencia_Cardiaca, ID_Historia, ID_Veterinario, ID_Tratamiento) VALUES
('2025-10-05', 'Control de rutina. Mascota en buen estado general. Vacunación al día.', 'Recomendar desparasitación en 3 meses. Dieta balanceada.', 25.50, 38.30, 120, 1, 1, NULL),
('2025-09-30', 'Consulta por problemas digestivos.', 'Mejoría notable con dieta blanda', 3.20, 38.60, 130, 4, 3, 1),
('2025-10-02', 'Tratamiento para infección ocular.', 'Ojo izquierdo con secreción reducida', 4.00, 38.20, 125, 6, 3, 2),
('2025-10-03', 'Control post-operatorio de esterilización.', 'Herida quirúrgica limpia, sin complicaciones', 4.50, 38.10, 115, 2, 3, 3),
('2025-09-20', 'Cirugía de fractura en pata delantera derecha. Fractura limpia en radio.', 'Paciente estabilizado pre-quirúrgicamente. Procedimiento bajo anestesia general.', 28.50, 37.50, 90, 12, 2, 4),
('2025-09-25', 'Extracción de tumor benigno en región abdominal. Masa de 3cm de diámetro.', 'Biopsia enviada a laboratorio. Sutura intradérmica para mejor cicatrización.', 22.30, 38.20, 110, 5, 2, 5),
('2025-10-01', 'Cirugía reconstructiva por herida profunda en lomo. Injerto de piel autólogo.', 'Zona donante: región lateral. Control estricto de signos vitales post-operatorios.', 6.20, 37.80, 125, 8, 2, 6);

-- =====================================================
-- INSERTAR PRODUCTOS
-- =====================================================
INSERT INTO Producto (Nombre, Descripcion, Categoria, Cantidad_Stock, Stock_Minimo, Precio_Compra, Precio_Venta, Fecha_Vencimiento, Proveedor) VALUES
('Vacuna Triple Felina', 'Vacuna para gatos contra panleucopenia, calicivirus y rinotraqueitis', 'Vacuna', 50, 10, 25.00, 45.00, '2026-12-31', 'LabVet S.A.'),
('Antiparasitario Interno', 'Tabletas para desparasitación interna en perros y gatos', 'Medicamento', 100, 20, 8.50, 15.00, '2027-06-30', 'PetCare Labs'),
('Shampoo Antiséptico', 'Shampoo para problemas dermatológicos en mascotas', 'Material_Medico', 30, 5, 12.00, 22.00, '2028-03-15', 'DermVet'),
('Alimento Premium Puppy', 'Alimento balanceado para cachorros de razas medianas', 'Alimento', 200, 30, 35.00, 60.00, '2026-08-20', 'NutriPet'),
('Suplemento Articular', 'Suplemento para salud articular en perros senior', 'Suplemento', 75, 15, 18.00, 32.00, '2027-11-10', 'JointCare');

-- =====================================================
-- INSERTAR TRATAMIENTO_PRODUCTO
-- =====================================================
INSERT INTO Tratamiento_Producto (ID_Tratamiento, ID_Producto, Cantidad_Utilizada, Dosis, Frecuencia, Duracion_Dias) VALUES
(2, 2, 1, '1 tableta', 'Cada 24 horas', 5),
(4, 1, 1, '1 dosis', 'Una sola aplicación', NULL),
(5, 3, 1, 'Aplicación tópica', 'Cada 3 días', 14);

-- =====================================================
-- INSERTAR FACTURAS
-- =====================================================
INSERT INTO Factura (Fecha_Factura, Subtotal, IVA, Descuento, Total, Estado_Factura, Fecha_Vencimiento, ID_Cliente, ID_Tratamiento) VALUES
('2025-10-05', 150.00, 28.50, 0.00, 178.50, 'Pagada', '2025-10-20', 1, 1),
('2025-10-06', 320.00, 60.80, 20.00, 360.80, 'Pendiente', '2025-10-26', 2, 4),
('2025-10-07', 85.00, 16.15, 0.00, 101.15, 'Pagada', '2025-10-27', 3, 2);

-- =====================================================
-- INSERTAR PAGOS
-- =====================================================
INSERT INTO Pago (Fecha_Pago, Monto, Metodo_Pago, Referencia_Pago, Estado_Pago, ID_Factura) VALUES
('2025-10-05', 178.50, 'Tarjeta_Credito', 'TXN-001234', 'Procesado', 1),
('2025-10-07', 101.15, 'Efectivo', 'EF-005678', 'Procesado', 3);

-- =====================================================
-- FIN DE DATOS DE PRUEBA
-- =====================================================

SELECT 'Datos de prueba insertados exitosamente!' AS Mensaje;
SELECT 'Usuarios creados con contraseñas genéricas:' AS Info;
SELECT 'Admin: admin@clinicaveterinaria.com / admin123' AS Credenciales;
SELECT 'Veterinario: ana.vet@clinicaveterinaria.com / vet123' AS Credenciales;
SELECT 'Cliente: ana.garcia@email.com / cliente123' AS Credenciales;
