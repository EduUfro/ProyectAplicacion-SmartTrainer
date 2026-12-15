//4 tests, registro valido, conflictuado, errores y invalido

package com.smarttrainer.service;

import com.smarttrainer.dto.RegisterRequestDTO;
import com.smarttrainer.model.Usuario;
import com.smarttrainer.repository.UsuarioRepository;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;

import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.server.ResponseStatusException;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class AuthServiceTest {

    @Mock
    private UsuarioRepository usuarioRepository;

    @Mock
    private PasswordEncoder passwordEncoder;

    @Mock
    private JwtService jwtService;

    @InjectMocks
    private AuthService authService;

    @Test
    void registerUser_datosValidos_usuarioGuardado() {

        RegisterRequestDTO dto = new RegisterRequestDTO(
                "Eduardo",
                "eduardo@gmail.com",
                "Password123",
                75.0f,
                175,
                22,
                "male"
        );

        when(usuarioRepository.findByEmail("eduardo@gmail.com"))
                .thenReturn(Optional.empty());

        when(passwordEncoder.encode("Password123"))
                .thenReturn("hashedPassword");

        authService.registerUser(dto);

        ArgumentCaptor<Usuario> captor =
                ArgumentCaptor.forClass(Usuario.class);

        verify(usuarioRepository).saveAndFlush(captor.capture());

        Usuario usuario = captor.getValue();

        assertEquals("Eduardo", usuario.getNombre());
        assertEquals("eduardo@gmail.com", usuario.getEmail());
        assertEquals("hashedPassword", usuario.getPasswordHash());

        verify(passwordEncoder).encode("Password123");
    }

    @Test
    void registerUser_emailExistente_lanzaConflict() {

        RegisterRequestDTO dto = new RegisterRequestDTO(
                "Eduardo",
                "eduardo@gmail.com",
                "Password123",
                75.0f,
                175,
                22,
                "male"
        );

        when(usuarioRepository.findByEmail("eduardo@gmail.com"))
                .thenReturn(Optional.of(new Usuario()));

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> authService.registerUser(dto)
        );

        assertEquals(HttpStatus.CONFLICT, exception.getStatusCode());

        verify(usuarioRepository, never()).saveAndFlush(any());
    }

    @Test
    void registerUser_datosInvalidos_lanzaBadRequest() {

        RegisterRequestDTO dto = new RegisterRequestDTO(
                "",
                "eduardo@gmail.com",
                "Password123",
                75.0f,
                175,
                22,
                "male"
        );

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> authService.registerUser(dto)
        );

        assertEquals(HttpStatus.BAD_REQUEST, exception.getStatusCode());

        verifyNoInteractions(usuarioRepository);
        verifyNoInteractions(passwordEncoder);
    }

    @Test
    void registerUser_errorIntegridadBD_lanzaConflict() {

        RegisterRequestDTO dto = new RegisterRequestDTO(
                "Eduardo",
                "eduardo@gmail.com",
                "Password123",
                75.0f,
                175,
                22,
                "male"
        );

        when(usuarioRepository.findByEmail("eduardo@gmail.com"))
                .thenReturn(Optional.empty());

        when(passwordEncoder.encode("Password123"))
                .thenReturn("hashedPassword");

        when(usuarioRepository.saveAndFlush(any(Usuario.class)))
                .thenThrow(new DataIntegrityViolationException("Error"));

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> authService.registerUser(dto)
        );

        assertEquals(HttpStatus.CONFLICT, exception.getStatusCode());
    }
}