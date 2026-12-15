// UC-06
package com.smarttrainer.integration;

import com.smarttrainer.model.Usuario;
import com.smarttrainer.repository.UsuarioRepository;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.authentication;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class EntrenamientoIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private UsuarioRepository usuarioRepository;

    @Autowired
    private org.springframework.security.crypto.password.PasswordEncoder passwordEncoder;

    @Autowired
    private JdbcTemplate jdbc;

    private Usuario usuario;
    private List<Long> ejercicios;
    private final String fecha = "2026-12-15";

    @BeforeEach
    void prepararDatos() {

        usuario = new Usuario();
        usuario.setNombre("Usuario Entrenamiento");
        usuario.setEmail("entrenamiento@test.com");
        usuario.setPasswordHash(passwordEncoder.encode("Password123!"));
        usuario.setAltura_cm(175);
        usuario.setPeso_inicial_kg(70.5f);
        usuario.setFecha_registro(LocalDate.now());

        usuario = usuarioRepository.saveAndFlush(usuario);

        ejercicios = jdbc.queryForList(
                "SELECT id FROM public.ejercicio ORDER BY id LIMIT 2",
                Long.class
        );

        if (ejercicios.size() < 2) {
            throw new IllegalStateException(
                    "Se necesitan al menos dos ejercicios para las pruebas"
            );
        }
    }

    private org.springframework.test.web.servlet.request.RequestPostProcessor autenticacion() {
        var auth = new UsernamePasswordAuthenticationToken(
                usuario.getId(),
                null,
                List.of(new SimpleGrantedAuthority("ROLE_USER"))
        );

        return authentication(auth);
    }

    // UC-06: registrar series y guardar una sesión
    @Test
    void deberiaRegistrarEntrenamientoYGuardarSesion() throws Exception {

        String json = """
                {
                    "fecha": "%s",
                    "series": [
                        {
                            "ejercicioId": %d,
                            "numeroSerie": 1,
                            "repeticiones": 12,
                            "pesoKg": 20.0
                        },
                        {
                            "ejercicioId": %d,
                            "numeroSerie": 2,
                            "repeticiones": 10,
                            "pesoKg": 25.0
                        }
                    ]
                }
                """.formatted(fecha, ejercicios.get(0), ejercicios.get(0));

        mockMvc.perform(put("/api/usuarios/me/entrenamientos/" + fecha)
                        .with(autenticacion())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.fecha").value(fecha))
                .andExpect(jsonPath("$.series.length()").value(2));

        // Verificar que la sesión quedó almacenada y puede recuperarse.
        mockMvc.perform(get("/api/usuarios/me/entrenamientos")
                        .with(autenticacion()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].fecha").value(fecha))
                .andExpect(jsonPath("$[0].series.length()").value(2))
                .andExpect(jsonPath("$[0].series[0].pesoKg").value(20.0));
    }

    // UC-06: agregar un ejercicio que no estaba en la rutina original
    @Test
    void deberiaPermitirAgregarEjercicioExtra() throws Exception {

        String json = """
                {
                    "fecha": "%s",
                    "series": [
                        {
                            "ejercicioId": %d,
                            "numeroSerie": 1,
                            "repeticiones": 12,
                            "pesoKg": 20.0
                        },
                        {
                            "ejercicioId": %d,
                            "numeroSerie": 1,
                            "repeticiones": 15,
                            "pesoKg": 10.0
                        }
                    ]
                }
                """.formatted(fecha, ejercicios.get(0), ejercicios.get(1));

        mockMvc.perform(put("/api/usuarios/me/entrenamientos/" + fecha)
                        .with(autenticacion())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.series.length()").value(2));

        mockMvc.perform(get("/api/usuarios/me/entrenamientos")
                        .with(autenticacion()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].series.length()").value(2))
                .andExpect(jsonPath("$[0].series[0].ejercicioId")
                        .value(ejercicios.get(0)))
                .andExpect(jsonPath("$[0].series[1].ejercicioId")
                        .value(ejercicios.get(1)));
    }

    // UC-06: bloquear pesos negativos
    @Test
    void deberiaRechazarPesoNegativo() throws Exception {

        String json = """
                {
                    "fecha": "%s",
                    "series": [
                        {
                            "ejercicioId": %d,
                            "numeroSerie": 1,
                            "repeticiones": 12,
                            "pesoKg": -5.0
                        }
                    ]
                }
                """.formatted(fecha, ejercicios.get(0));

        mockMvc.perform(put("/api/usuarios/me/entrenamientos/" + fecha)
                        .with(autenticacion())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isBadRequest());
    }

    // UC-06: bloquear repeticiones menores a uno
    @Test
    void deberiaRechazarRepeticionesMenoresAUno() throws Exception {

        String json = """
                {
                    "fecha": "%s",
                    "series": [
                        {
                            "ejercicioId": %d,
                            "numeroSerie": 1,
                            "repeticiones": 0,
                            "pesoKg": 20.0
                        }
                    ]
                }
                """.formatted(fecha, ejercicios.get(0));

        mockMvc.perform(put("/api/usuarios/me/entrenamientos/" + fecha)
                        .with(autenticacion())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isBadRequest());
    }

    // UC-06: bloquear número de serie menor a uno
    @Test
    void deberiaRechazarNumeroDeSerieMenorAUno() throws Exception {

        String json = """
                {
                    "fecha": "%s",
                    "series": [
                        {
                            "ejercicioId": %d,
                            "numeroSerie": 0,
                            "repeticiones": 12,
                            "pesoKg": 20.0
                        }
                    ]
                }
                """.formatted(fecha, ejercicios.get(0));

        mockMvc.perform(put("/api/usuarios/me/entrenamientos/" + fecha)
                        .with(autenticacion())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isBadRequest());
    }
}
