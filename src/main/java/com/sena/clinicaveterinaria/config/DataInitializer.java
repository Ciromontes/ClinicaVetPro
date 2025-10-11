package com.sena.clinicaveterinaria.config;

import com.sena.clinicaveterinaria.model.Cliente;
import com.sena.clinicaveterinaria.model.Mascota;
import com.sena.clinicaveterinaria.model.Usuario;
import com.sena.clinicaveterinaria.repository.ClienteRepository;
import com.sena.clinicaveterinaria.repository.MascotaRepository;
import com.sena.clinicaveterinaria.repository.UsuarioRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@Configuration
@RequiredArgsConstructor
@Slf4j
public class DataInitializer {

    private final UsuarioRepository usuarioRepository;
    private final ClienteRepository clienteRepository;
    private final MascotaRepository mascotaRepository;
    private final BCryptPasswordEncoder passwordEncoder;

    @Bean
    public CommandLineRunner initData() {
        return args -> {
            if (usuarioRepository.count() == 0) {
                log.info("🔧 Inicializando usuarios de prueba para H2 Database con BCrypt...");

                // Usuario ADMIN
                Usuario admin = new Usuario();
                admin.setNombre("Administrador");
                admin.setEmail("admin@clinicaveterinaria.com");
                admin.setPassword(passwordEncoder.encode("admin123"));
                admin.setRol("ADMIN");
                admin.setActivo(true);
                usuarioRepository.save(admin);
                log.info("✅ Usuario ADMIN creado: {} (password encriptada con BCrypt)", admin.getEmail());

                // Usuario VETERINARIO
                Usuario userVet = new Usuario();
                userVet.setNombre("Ana Veterinaria");
                userVet.setEmail("ana.vet@clinicaveterinaria.com");
                userVet.setPassword(passwordEncoder.encode("vet123"));
                userVet.setRol("VETERINARIO");
                userVet.setActivo(true);
                usuarioRepository.save(userVet);
                log.info("✅ Usuario VETERINARIO creado: {} (password encriptada con BCrypt)", userVet.getEmail());

                // Usuario CLIENTE
                Usuario userCliente = new Usuario();
                userCliente.setNombre("Ana García");
                userCliente.setEmail("ana.garcia@email.com");
                userCliente.setPassword(passwordEncoder.encode("cliente123"));
                userCliente.setRol("CLIENTE");
                userCliente.setActivo(true);
                usuarioRepository.save(userCliente);
                log.info("✅ Usuario CLIENTE creado: {} (password encriptada con BCrypt)", userCliente.getEmail());

                log.info("🎉 Datos de prueba inicializados correctamente con contraseñas BCrypt");
                log.info("📝 Credenciales de prueba:");
                log.info("   ADMIN: admin@clinicaveterinaria.com / admin123");
                log.info("   VETERINARIO: ana.vet@clinicaveterinaria.com / vet123");
                log.info("   CLIENTE: ana.garcia@email.com / cliente123");
            } else {
                log.info("ℹ️ Base de datos ya contiene usuarios. Omitiendo inicialización completa.");

                // VERIFICAR Y REENCRIPTAR CONTRASEÑAS SI ES NECESARIO
                log.info("🔍 Verificando contraseñas existentes...");
                List<Usuario> usuarios = usuarioRepository.findAll();
                boolean algunaReencriptada = false;
                for (Usuario u : usuarios) {
                    if (!u.getPassword().startsWith("$2a$") && !u.getPassword().startsWith("$2b$")) {
                        log.warn("⚠️ Usuario {} tiene contraseña sin BCrypt. Reencriptando...", u.getEmail());
                        String passwordOriginal = u.getPassword();
                        u.setPassword(passwordEncoder.encode(passwordOriginal));
                        usuarioRepository.save(u);
                        log.info("✅ Contraseña reencriptada para: {}", u.getEmail());
                        algunaReencriptada = true;
                    }
                }
                if (!algunaReencriptada) {
                    log.info("✅ Todas las contraseñas ya están encriptadas con BCrypt");
                }
            }

            // =====================================================
            // AÑADIR USUARIO Y CLIENTE DE DEMO (Juan Pérez) SI NO EXISTEN
            // Esto se ejecuta siempre y asegura que el usuario de la demo esté disponible
            // =====================================================
            String demoEmail = "juan.perez@email.com";
            if (usuarioRepository.findByEmail(demoEmail) == null) {
                log.info("🔎 Usuario de demo no encontrado. Creando cliente y usuario de demo: {}", demoEmail);

                // Crear Cliente
                Cliente cliente = new Cliente();
                cliente.setNombre("Juan");
                cliente.setApellidos("Pérez");
                cliente.setIdentificacion("6070809010");
                cliente.setDireccion("Calle Demo 1 #1-01");
                cliente.setTelefono("3109998888");
                cliente.setCorreo(demoEmail);
                clienteRepository.save(cliente);
                log.info("✅ Cliente creado para demo: {} (ID={})", demoEmail, cliente.getIdCliente());

                // Crear Usuario asociado con contraseña codificada
                Usuario demoUser = new Usuario();
                demoUser.setNombre("Juan Pérez");
                demoUser.setEmail(demoEmail);
                demoUser.setPassword(passwordEncoder.encode("123456"));
                demoUser.setRol("CLIENTE");
                demoUser.setActivo(true);
                demoUser.setIdCliente(cliente.getIdCliente());
                usuarioRepository.save(demoUser);
                log.info("✅ Usuario DEMO creado: {} (cliente ID={}) - password BCrypt", demoEmail, cliente.getIdCliente());

                // Crear 3 mascotas asociadas
                List<Mascota> mascotas = new ArrayList<>();
                Mascota m1 = new Mascota();
                m1.setNombre("Buddy");
                m1.setEspecie(Mascota.Especie.Perro);
                m1.setRaza("Beagle");
                m1.setEdad(2);
                m1.setPeso(new BigDecimal("10.00"));
                m1.setColor("Tricolor");
                m1.setSexo(Mascota.Sexo.Macho);
                m1.setCliente(cliente);
                mascotas.add(m1);

                Mascota m2 = new Mascota();
                m2.setNombre("Nemo");
                m2.setEspecie(Mascota.Especie.Otro);
                m2.setRaza("Goldfish");
                m2.setEdad(1);
                m2.setPeso(new BigDecimal("0.20"));
                m2.setColor("Naranja");
                m2.setSexo(Mascota.Sexo.Macho);
                m2.setCliente(cliente);
                mascotas.add(m2);

                Mascota m3 = new Mascota();
                m3.setNombre("Kira");
                m3.setEspecie(Mascota.Especie.Gato);
                m3.setRaza("Siames");
                m3.setEdad(3);
                m3.setPeso(new BigDecimal("4.00"));
                m3.setColor("Blanco");
                m3.setSexo(Mascota.Sexo.Hembra);
                m3.setCliente(cliente);
                mascotas.add(m3);

                mascotaRepository.saveAll(mascotas);
                log.info("✅ 3 mascotas creadas para el cliente de demo ({}).", demoEmail);
            } else {
                log.info("ℹ️ Usuario de demo ya existe: {}", demoEmail);
            }
        };
    }
}
