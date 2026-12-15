package com.smarttrainer.controller;
import com.smarttrainer.dto.*;
import com.smarttrainer.service.PerfilService;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.util.List;
@RestController
@RequestMapping("/api/usuarios/me")
public class PerfilController {
    private final PerfilService perfiles;
    public PerfilController(PerfilService perfiles) { this.perfiles = perfiles; }
    @PutMapping
    public UsuarioPerfilDTO actualizar(@AuthenticationPrincipal Long id, @RequestBody ActualizarPerfilDTO dto) {
        return perfiles.actualizar(id, dto);
    }
    @PostMapping("/pesos")
    public UsuarioPerfilDTO registrarPeso(@AuthenticationPrincipal Long id, @RequestBody RegistrarPesoDTO dto) {
        return perfiles.registrarPeso(id, dto);
    }
    @GetMapping("/pesos")
    public List<RegistroPesoDTO> historial(@AuthenticationPrincipal Long id) {
        return perfiles.historial(id);
    }
}
