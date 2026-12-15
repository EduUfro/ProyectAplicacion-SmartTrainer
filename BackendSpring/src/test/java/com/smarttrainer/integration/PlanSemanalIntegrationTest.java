//UC-08
package com.smarttrainer.integration;

import com.smarttrainer.repository.UsuarioRepository;
import com.smarttrainer.model.Usuario;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.RequestPostProcessor;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.authentication;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class PlanSemanalIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private UsuarioRepository usuarioRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    private Usuario usuario;

    @BeforeEach
    void prepararUsuario() {
        usuario = new Usuario();
        usuario.setNombre("Usuario Plan");
        usuario.setEmail("plan@test.com");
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
    void deberiaConsultarPlanSemanalVacio() throws Exception {
        mockMvc.perform(get("/api/usuarios/me/plan")
                        .with(autenticacion()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.dias").isEmpty());
    }

    @Test
    void deberiaGuardarPlanSemanal() throws Exception {
        String json = """
                {
                    "dias": [
                        "chest",
                        "back",
                        "shoulders",
                        "arms",
                        "core",
                        "legs",
                        "rest"
                    ]
                }
                """;

        mockMvc.perform(put("/api/usuarios/me/plan")
                        .with(autenticacion())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.dias.length()").value(7))
                .andExpect(jsonPath("$.dias[0]").value("chest"))
                .andExpect(jsonPath("$.dias[6]").value("rest"));
    }

    @Test
    void deberiaActualizarPlanExistente() throws Exception {
        String jsonInicial = """
                {"dias":["chest","back","shoulders","arms","core","legs","rest"]}
                """;

        String jsonNuevo = """
                {"dias":["legs","back","chest","arms","core","cardio","rest"]}
                """;

        mockMvc.perform(put("/api/usuarios/me/plan")
                .with(autenticacion())
                .contentType(MediaType.APPLICATION_JSON)
                .content(jsonInicial));

        mockMvc.perform(put("/api/usuarios/me/plan")
                        .with(autenticacion())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(jsonNuevo))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.dias[0]").value("legs"))
                .andExpect(jsonPath("$.dias[5]").value("cardio"));
    }

    @Test
    void deberiaRechazarPlanConMenosDeSieteDias() throws Exception {
        String json = """
                {"dias":["chest","back","legs"]}
                """;

        mockMvc.perform(put("/api/usuarios/me/plan")
                        .with(autenticacion())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isBadRequest());
    }

    @Test
    void deberiaRechazarGrupoMuscularInvalido() throws Exception {
        String json = """
                {"dias":["chest","back","shoulders","arms","core","legs","invalid"]}
                """;

        mockMvc.perform(put("/api/usuarios/me/plan")
                        .with(autenticacion())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isBadRequest());
    }

    @Test
    void deberiaRechazarConsultaSinAutenticacion() throws Exception {
        mockMvc.perform(get("/api/usuarios/me/plan"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void deberiaRechazarActualizacionSinAutenticacion() throws Exception {
        mockMvc.perform(put("/api/usuarios/me/plan")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"dias":["chest","back","shoulders","arms","core","legs","rest"]}
                                """))
                .andExpect(status().isUnauthorized());
    }
}
