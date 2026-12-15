//UC-01
package com.smarttrainer.integration;

import com.smarttrainer.repository.UsuarioRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class RegistroIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private UsuarioRepository usuarioRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Test
    void registrarUsuario_conDatosValidos_debeCrearUsuario() throws Exception {

        String email = "registro@test.com";
        String password = "Password123!";

        String json = """
                {
                    "nombre": "Usuario Prueba",
                    "email": "%s",
                    "password": "%s",
                    "altura": 175,
                    "pesoInicial": 70.5
                }
                """.formatted(email, password);

        mockMvc.perform(post("/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isCreated());

        var usuario = usuarioRepository.findByEmail(email);

        assertTrue(usuario.isPresent());

        assertEquals("Usuario Prueba", usuario.get().getNombre());

        assertNotEquals(
                password,
                usuario.get().getPasswordHash()
        );

        assertTrue(
                passwordEncoder.matches(
                        password,
                        usuario.get().getPasswordHash()
                )
        );
    }

    @Test
    void registrarUsuario_conCorreoDuplicado_debeRechazarRegistro()
            throws Exception {

        String email = "duplicado@test.com";

        String json = """
                {
                    "nombre": "Usuario Prueba",
                    "email": "%s",
                    "password": "Password123!",
                    "altura": 175,
                    "pesoInicial": 70.5
                }
                """.formatted(email);

        // Primer registro
        mockMvc.perform(post("/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isCreated());

        // Segundo registro con el mismo correo
        mockMvc.perform(post("/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isConflict());

        assertEquals(
                1,
                usuarioRepository.countByEmail(email)
        );
    }
}
