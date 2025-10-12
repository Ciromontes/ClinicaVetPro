package com.sena.clinicaveterinaria.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/db")
@CrossOrigin(origins = "*")
public class DbAdminController {

    private final JdbcTemplate jdbcTemplate;

    public DbAdminController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @GetMapping("/tables")
    public ResponseEntity<List<String>> listTables() {
        // En H2, las tablas están en INFORMATION_SCHEMA.TABLES con schema PUBLIC por defecto
        String sql = "SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA='PUBLIC' ORDER BY TABLE_NAME";
        List<String> tables = jdbcTemplate.query(sql, (rs, i) -> rs.getString("TABLE_NAME"));
        return ResponseEntity.ok(tables);
    }
}

