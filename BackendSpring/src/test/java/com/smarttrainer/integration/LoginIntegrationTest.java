//UC-02
package com.smarttrainer.integration;

import com.smarttrainer.model.Usuario;
import com.smarttrainer.repository.UsuarioRepository;
import com.smarttrainer.service.JwtService;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.sql.Date;
import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class LoginIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private UsuarioRepository usuarioRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private JwtService jwtService;

    private final String email = "login@test.com";
    private final String password = "Password123!";

    private Usuario usuario;

    @BeforeEach
    void prepararUsuario() {

        usuario = new Usuario();

        usuario.setNombre("Usuario Prueba");
        usuario.setEmail(email);
        usuario.setPasswordHash(passwordEncoder.encode(password));
        usuario.setAltura_cm(175);
        usuario.setPeso_inicial_kg(70.5f);
        usuario.setFecha_registro(LocalDate.now());

        usuario = usuarioRepository.save(usuario);
    }

    @Test
    void login_conCredencialesValidas_debeRetornarToken() throws Exception {

        String json = """
                {
                    "email": "login@test.com",
                    "password": "Password123!"
                }
                """;

        String respuesta = mockMvc.perform(post("/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token").isNotEmpty())
                .andExpect(jsonPath("$.tokenType").isNotEmpty())
                .andExpect(jsonPath("$.expiresIn").isNumber())
                .andExpect(jsonPath("$.usuario").exists())
                .andReturn()
                .getResponse()
                .getContentAsString();

        var jsonRespuesta = tools.jackson.databind.json.JsonMapper.builder()
                .build()
                .readTree(respuesta);

        String token = jsonRespuesta.get("token").asText();

        Long userId = jwtService.validateAndGetUserId(token);

        assertEquals(usuario.getId(), userId);
    }

    @Test
    void login_conPasswordIncorrecta_debeRetornar401() throws Exception {

        String json = """
                {
                    "email": "login@test.com",
                    "password": "Incorrecta123!"
                }
                """;

        mockMvc.perform(post("/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isUnauthorized())
                .andExpect(content().string("Credenciales incorrectas"));
    }

    @Test
    void login_conEmailInexistente_debeRetornar401() throws Exception {

        String json = """
                {
                    "email": "inexistente@test.com",
                    "password": "Password123!"
                }
                """;

        mockMvc.perform(post("/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isUnauthorized())
                .andExpect(content().string("Credenciales incorrectas"));
    }
}
