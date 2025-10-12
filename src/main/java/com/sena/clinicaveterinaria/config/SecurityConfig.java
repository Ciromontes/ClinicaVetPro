package com.sena.clinicaveterinaria.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import java.util.Arrays;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    private final JwtAuthenticationFilter jwtAuthenticationFilter;

    public SecurityConfig(JwtAuthenticationFilter jwtAuthenticationFilter) {
        this.jwtAuthenticationFilter = jwtAuthenticationFilter;
    }

    @Bean
    public BCryptPasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
                .csrf(csrf -> csrf.disable())
                .cors(cors -> cors.configurationSource(corsConfigurationSource()))
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers("/", "/index.html", "/assets/**", "/static/**").permitAll()
                        // ✅ Permitir endpoints de salud y actuator SIN autenticación
                        .requestMatchers("/actuator/**", "/api/actuator/**", "/health", "/api/health").permitAll()
                        // ✅ H2 Console pública (solo en entornos locales)
                        .requestMatchers("/h2-console/**").permitAll()
                        .requestMatchers("/api/auth/**").permitAll()
                        // ✅ Endpoints de administración de BD (solo ADMIN)
                        .requestMatchers("/api/db/**").hasRole("ADMIN")
                        .requestMatchers("/api/citas/hoy").hasAnyRole("VETERINARIO", "ADMIN")
                        .requestMatchers("/api/citas/*/estado").hasAnyRole("VETERINARIO", "ADMIN")
                        // ✅ CLIENTES pueden ver el historial completo de sus mascotas
                        .requestMatchers("/api/historias/mascota/*/completo").hasAnyRole("CLIENTE", "VETERINARIO", "ADMIN")
                        // VETERINARIOS y ADMIN pueden agregar entradas médicas
                        .requestMatchers("/api/historias/**").hasAnyRole("VETERINARIO", "ADMIN")
                        // ✅ ADMIN puede gestionar usuarios (activar/desactivar)
                        .requestMatchers("/api/usuarios/*/estado").hasRole("ADMIN")
                        .requestMatchers("/api/usuarios/**").hasAnyRole("ADMIN", "VETERINARIO", "CLIENTE")
                        .requestMatchers("/api/**").authenticated()
                        .anyRequest().permitAll()
                )
                // ✅ Habilitar frames para H2 Console
                .headers(headers -> headers.frameOptions(frame -> frame.disable()))
                .sessionManagement(session -> session
                        .sessionCreationPolicy(SessionCreationPolicy.STATELESS)
                )
                .addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class);

        return http.build();
    }

    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration configuration = new CorsConfiguration();
        // ✅ Permitir tanto el frontend en desarrollo (5173) como a través de Nginx (80)
        configuration.setAllowedOrigins(Arrays.asList(
            "http://localhost:5173",
            "http://localhost",
            "http://localhost:80"
        ));
        configuration.setAllowedMethods(Arrays.asList("GET", "POST", "PUT", "DELETE", "OPTIONS"));
        configuration.setAllowedHeaders(Arrays.asList("Authorization", "Content-Type"));
        configuration.setAllowCredentials(true);

        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", configuration);
        return source;
    }
}