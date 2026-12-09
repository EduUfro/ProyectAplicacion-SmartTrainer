
package com.smarttrainer.controller;

import com.smarttrainer.dto.LoginRequestDTO;
import com.smarttrainer.dto.LoginResponseDTO;
import com.smarttrainer.dto.RegisterRequestDTO;
import com.smarttrainer.service.AuthService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("auth/login")
    public ResponseEntity<?> login(
            @RequestBody LoginRequestDTO userData) {

        LoginResponseDTO usuario =
                authService.searchUser(userData);

        if (usuario==null){
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("No existe");
        }

        return ResponseEntity.ok(usuario);
    }

    @PostMapping("auth/register")
    public ResponseEntity<?> register(
            @RequestBody RegisterRequestDTO registerData) {

        authService.registerUser(registerData);

        return ResponseEntity.status(HttpStatus.CREATED).body("Usuario registrado");
    }

}

