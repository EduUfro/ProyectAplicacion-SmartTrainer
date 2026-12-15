//UC-07
package com.smarttrainer.integration;

import java.time.LocalDate;
import java.util.List;

import com.smarttrainer.model.Usuario;
import com.smarttrainer.repository.UsuarioRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.RequestPostProcessor;
import org.springframework.transaction.annotation.Transactional;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.authentication;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class HistorialIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private UsuarioRepository usuarioRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    private Usuario usuario;

    @BeforeEach
    void prepararDatos() {
        usuario = new Usuario();
        usuario.setNombre("Usuario Historial");
        usuario.setEmail("historial@test.com");
        usuario.setPasswordHash(passwordEncoder.encode("Password123!"));
        usuario.setAltura_cm(175);
        usuario.setPeso_inicial_kg(70.5f);
        usuario.setFecha_registro(LocalDate.now());

        usuario = usuarioRepository.saveAndFlush(usuario);
    }

    private RequestPostProcessor autenticacion() {
        var auth = new UsernamePasswordAuthenticationToken(
                usuario.getId(),
                null,
                List.of(new SimpleGrantedAuthority("ROLE_USER"))
        );

        return authentication(auth);
    }

    @Test
    void usuarioNuevoDeberiaObtenerHistorialVacio() throws Exception {
        mockMvc.perform(get("/api/usuarios/me/entrenamientos")
                        .with(autenticacion()))
                .andExpect(status().isOk())
                .andExpect(content().json("[]"));
    }

    @Test
    void deberiaRechazarConsultaSinAutenticacion() throws Exception {
        mockMvc.perform(get("/api/usuarios/me/entrenamientos"))
                .andExpect(status().isUnauthorized());
    }
}