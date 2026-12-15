//15 tests, actualización de datos personales, el registro de peso, consulta del historial de peso, validaciones de datos ingresados y manejo de usuarios inexistentes, información inválida o solicitudes sin identificación de usuario.

package com.smarttrainer.service;

import com.smarttrainer.dto.*;
import com.smarttrainer.model.RegistroPeso;
import com.smarttrainer.model.Usuario;
import com.smarttrainer.repository.RegistroPesoRepository;
import com.smarttrainer.repository.UsuarioRepository;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;

import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class PerfilServiceTest {

    @Mock
    private UsuarioRepository usuarios;

    @Mock
    private RegistroPesoRepository pesos;

    @InjectMocks
    private PerfilService perfilService;

    private Usuario usuario;

    @BeforeEach
    void setUp() {
        usuario = new Usuario();
        usuario.setId(1L);
        usuario.setNombre("Eduardo");
        usuario.setAltura_cm(175);
        usuario.setEdad(22);
        usuario.setSexo("male");
    }

    @Test
    void actualizar_datosValidos_actualizaPerfil() {

        ActualizarPerfilDTO dto = new ActualizarPerfilDTO(
                "Nuevo Nombre",
                180,
                23,
                "male"
        );

        when(usuarios.findLockedById(1L))
                .thenReturn(Optional.of(usuario));

        UsuarioPerfilDTO resultado =
                perfilService.actualizar(1L, dto);

        assertNotNull(resultado);
        assertEquals("Nuevo Nombre", usuario.getNombre());
        assertEquals(180, usuario.getAltura_cm());
        assertEquals(23, usuario.getEdad());
        assertEquals("male", usuario.getSexo());

        verify(usuarios).findLockedById(1L);
    }

    @Test
    void actualizar_nombreVacio_lanzaBadRequest() {

        ActualizarPerfilDTO dto = new ActualizarPerfilDTO(
                "",
                180,
                23,
                "male"
        );

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> perfilService.actualizar(1L, dto)
        );

        assertEquals(
                HttpStatus.BAD_REQUEST,
                exception.getStatusCode()
        );

        verifyNoInteractions(usuarios);
    }

    @Test
    void actualizar_alturaInvalida_lanzaBadRequest() {

        ActualizarPerfilDTO dto = new ActualizarPerfilDTO(
                "Eduardo",
                350,
                23,
                "male"
        );

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> perfilService.actualizar(1L, dto)
        );

        assertEquals(HttpStatus.BAD_REQUEST, exception.getStatusCode());
    }

    @Test
    void actualizar_sexoInvalido_lanzaBadRequest() {

        ActualizarPerfilDTO dto = new ActualizarPerfilDTO(
                "Eduardo",
                180,
                23,
                "Masculino"
        );

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> perfilService.actualizar(1L, dto)
        );

        assertEquals(HttpStatus.BAD_REQUEST, exception.getStatusCode());
    }

    @Test
    void actualizar_usuarioInexistente_lanzaUnauthorized() {

        ActualizarPerfilDTO dto = new ActualizarPerfilDTO(
                "Eduardo",
                180,
                23,
                "male"
        );

        when(usuarios.findLockedById(1L))
                .thenReturn(Optional.empty());

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> perfilService.actualizar(1L, dto)
        );

        assertEquals(HttpStatus.UNAUTHORIZED, exception.getStatusCode());
    }

    @Test
    void actualizar_idNulo_lanzaUnauthorized() {

        ActualizarPerfilDTO dto = new ActualizarPerfilDTO(
                "Eduardo",
                180,
                23,
                "male"
        );

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> perfilService.actualizar(null, dto)
        );

        assertEquals(HttpStatus.UNAUTHORIZED, exception.getStatusCode());

        verifyNoInteractions(usuarios);
    }

    @Test
    void registrarPeso_datosValidos_guardaRegistro() {

        RegistrarPesoDTO dto = new RegistrarPesoDTO(75.5f);

        when(usuarios.findLockedById(1L))
                .thenReturn(Optional.of(usuario));

        UsuarioPerfilDTO resultado =
                perfilService.registrarPeso(1L, dto);

        assertNotNull(resultado);
        assertEquals(75.5f, usuario.getPesoActualKg());

        verify(usuarios).findLockedById(1L);
        verify(pesos).save(any(RegistroPeso.class));
    }

    @Test
    void registrarPeso_pesoNulo_lanzaBadRequest() {

        RegistrarPesoDTO dto = new RegistrarPesoDTO(null);

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> perfilService.registrarPeso(1L, dto)
        );

        assertEquals(HttpStatus.BAD_REQUEST, exception.getStatusCode());

        verifyNoInteractions(usuarios);
        verifyNoInteractions(pesos);
    }

    @Test
    void registrarPeso_pesoNegativo_lanzaBadRequest() {

        RegistrarPesoDTO dto = new RegistrarPesoDTO(-10f);

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> perfilService.registrarPeso(1L, dto)
        );

        assertEquals(HttpStatus.BAD_REQUEST, exception.getStatusCode());
    }

    @Test
    void registrarPeso_pesoSuperiorAlLimite_lanzaBadRequest() {

        RegistrarPesoDTO dto = new RegistrarPesoDTO(1001f);

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> perfilService.registrarPeso(1L, dto)
        );

        assertEquals(HttpStatus.BAD_REQUEST, exception.getStatusCode());
    }

    @Test
    void registrarPeso_usuarioInexistente_lanzaUnauthorized() {

        RegistrarPesoDTO dto = new RegistrarPesoDTO(75f);

        when(usuarios.findLockedById(1L))
                .thenReturn(Optional.empty());

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> perfilService.registrarPeso(1L, dto)
        );

        assertEquals(HttpStatus.UNAUTHORIZED, exception.getStatusCode());

        verify(pesos, never()).save(any(RegistroPeso.class));
    }

    @Test
    void historial_usuarioExistente_devuelveRegistros() {

        when(usuarios.existsById(1L)).thenReturn(true);

        when(pesos.findTop100ByUsuario_IdOrderByIdDesc(1L))
                .thenReturn(List.of(
                        new RegistroPeso(usuario, 75f, Instant.now()),
                        new RegistroPeso(usuario, 76f, Instant.now())
                ));

        List<RegistroPesoDTO> resultado =
                perfilService.historial(1L);

        assertNotNull(resultado);
        assertEquals(2, resultado.size());

        verify(usuarios).existsById(1L);
        verify(pesos).findTop100ByUsuario_IdOrderByIdDesc(1L);
    }

    @Test
    void historial_usuarioSinRegistros_devuelveListaVacia() {

        when(usuarios.existsById(1L)).thenReturn(true);

        when(pesos.findTop100ByUsuario_IdOrderByIdDesc(1L))
                .thenReturn(List.of());

        List<RegistroPesoDTO> resultado =
                perfilService.historial(1L);

        assertNotNull(resultado);
        assertTrue(resultado.isEmpty());
    }

    @Test
    void historial_usuarioInexistente_lanzaUnauthorized() {

        when(usuarios.existsById(1L)).thenReturn(false);

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> perfilService.historial(1L)
        );

        assertEquals(HttpStatus.UNAUTHORIZED, exception.getStatusCode());

        verify(pesos, never())
                .findTop100ByUsuario_IdOrderByIdDesc(anyLong());
    }

    @Test
    void historial_idNulo_lanzaUnauthorized() {

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> perfilService.historial(null)
        );

        assertEquals(HttpStatus.UNAUTHORIZED, exception.getStatusCode());

        verifyNoInteractions(usuarios);
        verifyNoInteractions(pesos);
    }
}
