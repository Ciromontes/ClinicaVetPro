package com.sena.clinicaveterinaria.config;

import com.sena.clinicaveterinaria.model.Usuario;
import com.sena.clinicaveterinaria.repository.UsuarioRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
@RequiredArgsConstructor
@Slf4j
public class DataInitializer {

    private final UsuarioRepository usuarioRepository;

    @Bean
    public CommandLineRunner initData() {
        return args -> {
            if (usuarioRepository.count() == 0) {
                log.info("🔧 Inicializando usuarios de prueba para H2 Database...");
                
                // Usuario ADMIN
                Usuario admin = new Usuario();
                admin.setNombre("Administrador");
                admin.setEmail("admin@clinicaveterinaria.com");
                admin.setPassword("admin123");
                admin.setRol("ADMIN");
                admin.setActivo(true);
                usuarioRepository.save(admin);
                log.info("✅ Usuario ADMIN creado: {}", admin.getEmail());

                // Usuario VETERINARIO
                Usuario userVet = new Usuario();
                userVet.setNombre("Ana Veterinaria");
                userVet.setEmail("ana.vet@clinicaveterinaria.com");
                userVet.setPassword("vet123");
                userVet.setRol("VETERINARIO");
                userVet.setActivo(true);
                usuarioRepository.save(userVet);
                log.info("✅ Usuario VETERINARIO creado: {}", userVet.getEmail());

                // Usuario CLIENTE
                Usuario userCliente = new Usuario();
                userCliente.setNombre("Ana García");
                userCliente.setEmail("ana.garcia@email.com");
                userCliente.setPassword("cliente123");
                userCliente.setRol("CLIENTE");
                userCliente.setActivo(true);
                usuarioRepository.save(userCliente);
                log.info("✅ Usuario CLIENTE creado: {}", userCliente.getEmail());

                log.info("🎉 Datos de prueba inicializados correctamente");
                log.info("📝 Credenciales de prueba:");
                log.info("   ADMIN: admin@clinicaveterinaria.com / admin123");
                log.info("   VETERINARIO: ana.vet@clinicaveterinaria.com / vet123");
                log.info("   CLIENTE: ana.garcia@email.com / cliente123");
            } else {
                log.info("ℹ️ Base de datos ya contiene usuarios. Omitiendo inicialización.");
            }
        };
    }
}
