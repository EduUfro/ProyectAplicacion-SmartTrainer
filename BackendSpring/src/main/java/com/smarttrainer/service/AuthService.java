package com.smarttrainer.service;

import com.smarttrainer.config.SecurityConfig;
import com.smarttrainer.dto.LoginRequestDTO;
import com.smarttrainer.dto.LoginResponseDTO;
import com.smarttrainer.dto.RegisterRequestDTO;
import com.smarttrainer.model.Usuario;
import com.smarttrainer.repository.UsuarioRepository;
import io.jsonwebtoken.security.Password;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.Optional;

@Service
public class AuthService {

    private final UsuarioRepository usuarioRepository;
    private final PasswordEncoder passwordEncoder;

    public AuthService(UsuarioRepository usuarioRepository, PasswordEncoder passwordEncoder) {
        this.usuarioRepository = usuarioRepository;
        this.passwordEncoder = passwordEncoder;
    }

    public LoginResponseDTO searchUser(LoginRequestDTO userData) {
        Optional<Usuario> usuario =
                usuarioRepository.findByEmail(userData.email());

        if (usuario.isEmpty()) {
            return null;
        }

        if (!passwordEncoder.matches(userData.password(), usuario.get().getPasswordHash())){
            return null;
        }
        return new LoginResponseDTO("ok");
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
