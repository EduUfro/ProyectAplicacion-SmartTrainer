package com.smarttrainer.service;

import com.smarttrainer.dto.LoginRequestDTO;
import com.smarttrainer.dto.LoginResponseDTO;
import com.smarttrainer.dto.RegisterRequestDTO;
import com.smarttrainer.model.Usuario;
import com.smarttrainer.repository.UsuarioRepository;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.Optional;

@Service
public class AuthService {

    private final UsuarioRepository usuarioRepository;

    public AuthService(UsuarioRepository usuarioRepository) {
        this.usuarioRepository = usuarioRepository;
    }

    public LoginResponseDTO searchUser(LoginRequestDTO userData) {
        Optional<Usuario> usuario =
                usuarioRepository.findByEmailAndPasswordHash(userData.email(), userData.password());

        if (usuario.isEmpty()) {
            return null;
        }
        return new LoginResponseDTO("ok");
    }

    public String registerUser(RegisterRequestDTO userData){

        if (usuarioRepository.findByEmail(userData.email()).isPresent()){
            return "Ya existe";
        }

        Usuario usuario = new Usuario();

        usuario.setEmail(userData.email());
        usuario.setPasswordHash(userData.password());
        usuario.setNombre(userData.nombre());
        usuario.setAltura_cm(userData.altura());
        usuario.setPeso_inicial_kg(userData.pesoInicial());
        usuario.setFecha_registro(LocalDate.now());

        usuarioRepository.save(usuario);

        return "Usuario Registrado";
    }
}
