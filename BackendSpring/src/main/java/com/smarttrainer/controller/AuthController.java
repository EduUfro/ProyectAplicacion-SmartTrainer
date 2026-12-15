package com.smarttrainer.controller;

import com.smarttrainer.dto.LoginRequestDTO;
import com.smarttrainer.dto.LoginResponseDTO;
import com.smarttrainer.dto.RegisterRequestDTO;
import com.smarttrainer.dto.UsuarioPerfilDTO;
import com.smarttrainer.service.AuthService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

@RestController
public class AuthController {
    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/auth/login")
    public ResponseEntity<?> login(@RequestBody LoginRequestDTO userData) {
        LoginResponseDTO respuesta = authService.searchUser(userData);
        if (respuesta == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Credenciales incorrectas");
        }
        return ResponseEntity.ok(respuesta);
    }

    @PostMapping("/auth/register")
    public ResponseEntity<?> register(@RequestBody RegisterRequestDTO registerData) {
        try {
            authService.registerUser(registerData);
            return ResponseEntity.status(HttpStatus.CREATED).body("Usuario registrado");
        } catch (ResponseStatusException ex) {
            return ResponseEntity.status(ex.getStatusCode()).body(ex.getReason());
        }
    }

    @GetMapping("/api/usuarios/me")
    public UsuarioPerfilDTO me(@AuthenticationPrincipal Long userId) {
        return authService.getProfile(userId);
    }
}
