package com.smarttrainer.controller;
import com.smarttrainer.dto.JornadaDTO;
import com.smarttrainer.service.JornadaService;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.util.List;
@RestController
@RequestMapping("/api/usuarios/me/entrenamientos")
public class JornadaController {
    private final JornadaService service;
    public JornadaController(JornadaService service) { this.service = service; }
    @GetMapping public List<JornadaDTO> historial(@AuthenticationPrincipal Long id) { return service.historial(id); }
    @PutMapping("/{fecha}") public JornadaDTO guardar(@AuthenticationPrincipal Long id,
        @PathVariable("fecha") String fecha, @RequestBody JornadaDTO dto) { return service.guardar(id, fecha, dto); }
}
