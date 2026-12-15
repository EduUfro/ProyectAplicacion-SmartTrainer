package com.smarttrainer.service;

import com.smarttrainer.dto.LoginRequestDTO;
import com.smarttrainer.dto.LoginResponseDTO;
import com.smarttrainer.dto.RegisterRequestDTO;
import com.smarttrainer.dto.UsuarioPerfilDTO;
import com.smarttrainer.model.Usuario;
import com.smarttrainer.repository.UsuarioRepository;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;

@Service
public class AuthService {
    private final UsuarioRepository usuarioRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public AuthService(UsuarioRepository usuarioRepository, PasswordEncoder passwordEncoder,
                       JwtService jwtService) {
        this.usuarioRepository = usuarioRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    public LoginResponseDTO searchUser(LoginRequestDTO userData) {
        if (userData == null || userData.email() == null || userData.password() == null ||
                userData.password().getBytes(StandardCharsets.UTF_8).length > 72) return null;
        var usuario = usuarioRepository.findByEmail(userData.email().trim());
        if (usuario.isEmpty() || !passwordEncoder.matches(userData.password(), usuario.get().getPasswordHash())) {
            return null;
        }
        Usuario user = usuario.get();
        return new LoginResponseDTO("ok", jwtService.generateToken(user.getId()), "Bearer",
                JwtService.EXPIRATION_SECONDS, UsuarioPerfilDTO.from(user));
    }

    public void registerUser(RegisterRequestDTO userData) {
        if (userData == null || userData.nombre() == null || userData.nombre().isBlank() ||
                userData.nombre().trim().length() > 255 || userData.email() == null ||
                userData.email().trim().length() > 255 ||
                !userData.email().trim().matches("^[^\\s@]++@[^\\s@.]++\\.[^\\s@.]++$") ||
                userData.password() == null || userData.password().length() < 8 ||
                userData.password().getBytes(StandardCharsets.UTF_8).length > 72 ||
                !PerfilService.pesoValido(userData.pesoInicial()) || !PerfilService.alturaValida(userData.altura()) ||
                !PerfilService.edadValida(userData.edad()) || !PerfilService.sexoValido(userData.sexo())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Datos de registro invalidos");
        }
        String email = userData.email().trim();
        if (usuarioRepository.findByEmail(email).isPresent()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "El correo ya esta registrado");
        }
        Usuario usuario = new Usuario();
        usuario.setEmail(email);
        usuario.setPasswordHash(passwordEncoder.encode(userData.password()));
        usuario.setNombre(userData.nombre().trim());
        usuario.setAltura_cm(userData.altura());
        usuario.setPeso_inicial_kg(userData.pesoInicial());
        usuario.setFecha_registro(LocalDate.now());
        usuario.setEdad(userData.edad());
        usuario.setSexo(userData.sexo());
        try {
            usuarioRepository.saveAndFlush(usuario);
        } catch (DataIntegrityViolationException ex) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "No se pudo registrar el usuario");
        }
    }

    public UsuarioPerfilDTO getProfile(Long userId) {
        return usuarioRepository.findById(userId).map(UsuarioPerfilDTO::from)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Usuario no encontrado"));
    }
}
