package com.smarttrainer.service;

import com.smarttrainer.dto.LoginRequestDTO;
import com.smarttrainer.dto.RegisterRequestDTO;
import com.smarttrainer.model.Usuario;
import com.smarttrainer.repository.UsuarioRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.LocalDate;


@Service
public class AuthService {

    private final UsuarioRepository usuarioRepository;
    private final JWTService jwtService;
    private final PasswordEncoder passwordEncoder;

    public AuthService(UsuarioRepository usuarioRepository, JWTService jwtService, PasswordEncoder passwordEncoder) {
        this.usuarioRepository = usuarioRepository;
        this.jwtService = jwtService;
        this.passwordEncoder = passwordEncoder;
    }

    public String loginUser(LoginRequestDTO userData) {

        Usuario usuario = usuarioRepository.findByEmail(userData.email())
                .orElseThrow(() ->
                        new RuntimeException("Este email no esta registrado"));

        if (!passwordEncoder.matches(userData.password(), usuario.getPasswordHash())){
            throw new RuntimeException("Contraseña o email incorrecto");
        }
        return jwtService.generateKey(usuario.getId());
    }

    public void registerUser(RegisterRequestDTO userData){

        if (usuarioRepository.findByEmail(userData.email()).isPresent()){
            throw new RuntimeException("El correo ya esta registrado");
        }

        Usuario usuario = new Usuario();

        usuario.setEmail(userData.email());
        usuario.setPasswordHash(passwordEncoder.encode(userData.password()));
        usuario.setNombre(userData.nombre());
        usuario.setAltura_cm(userData.altura());
        usuario.setPeso_inicial_kg(userData.pesoInicial());
        usuario.setFecha_registro(LocalDate.now());

        usuarioRepository.save(usuario);
    }
}
