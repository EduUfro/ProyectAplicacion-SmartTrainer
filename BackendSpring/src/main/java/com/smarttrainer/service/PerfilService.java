package com.smarttrainer.service;

import com.smarttrainer.dto.*;
import com.smarttrainer.model.RegistroPeso;
import com.smarttrainer.model.Usuario;
import com.smarttrainer.repository.RegistroPesoRepository;
import com.smarttrainer.repository.UsuarioRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import java.time.Instant;
import java.util.List;
import java.util.Set;

@Service
public class PerfilService {
    private final UsuarioRepository usuarios;
    private final RegistroPesoRepository pesos;
    public PerfilService(UsuarioRepository usuarios, RegistroPesoRepository pesos) {
        this.usuarios = usuarios; this.pesos = pesos;
    }
    // Limites tecnicos de validacion, no metas de salud.
    static boolean edadValida(Integer edad) { return edad == null || (edad >= 1 && edad <= 130); }
    static boolean sexoValido(String sexo) { return sexo == null || Set.of("male", "female", "other", "unknown").contains(sexo); }
    static boolean pesoValido(Float peso) { return peso != null && Float.isFinite(peso) && peso >= 1 && peso <= 1000; }
    static boolean alturaValida(Integer altura) { return altura != null && altura >= 1 && altura <= 300; }
    private static ResponseStatusException bad() { return new ResponseStatusException(HttpStatus.BAD_REQUEST, "Datos de perfil invalidos"); }
    private Usuario locked(Long id) {
        if (id == null) throw new ResponseStatusException(HttpStatus.UNAUTHORIZED);
        return usuarios.findLockedById(id).orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED));
    }
    @Transactional
    public UsuarioPerfilDTO actualizar(Long id, ActualizarPerfilDTO dto) {
        if (dto == null || dto.nombre() == null || dto.nombre().isBlank() || dto.nombre().trim().length() > 255 ||
                !alturaValida(dto.altura()) || !edadValida(dto.edad()) || !sexoValido(dto.sexo())) throw bad();
        Usuario u = locked(id);
        u.setNombre(dto.nombre().trim()); u.setAltura_cm(dto.altura()); u.setEdad(dto.edad()); u.setSexo(dto.sexo());
        return UsuarioPerfilDTO.from(u);
    }
    @Transactional
    public UsuarioPerfilDTO registrarPeso(Long id, RegistrarPesoDTO dto) {
        if (dto == null || !pesoValido(dto.pesoKg())) throw bad();
        Usuario u = locked(id);
        u.setPesoActualKg(dto.pesoKg());
        pesos.save(new RegistroPeso(u, dto.pesoKg(), Instant.now()));
        return UsuarioPerfilDTO.from(u);
    }
    @Transactional(readOnly = true)
    public List<RegistroPesoDTO> historial(Long id) {
        if (id == null || !usuarios.existsById(id)) throw new ResponseStatusException(HttpStatus.UNAUTHORIZED);
        return pesos.findTop100ByUsuario_IdOrderByIdDesc(id).stream().map(RegistroPesoDTO::from).toList();
    }
}
