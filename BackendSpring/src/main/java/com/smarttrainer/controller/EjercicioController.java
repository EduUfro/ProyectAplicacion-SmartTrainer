package com.smarttrainer.controller;

import com.smarttrainer.dto.EjercicioDTO;
import com.smarttrainer.service.EjercicioService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/ejercicios")
public class EjercicioController {
    private final EjercicioService ejercicios;

    public EjercicioController(EjercicioService ejercicios) {
        this.ejercicios = ejercicios;
    }

    @GetMapping
    public List<EjercicioDTO> listar(
            @RequestParam(name = "grupo", required = false) String grupo,
            @RequestParam(name = "dificultad", required = false) String dificultad,
            @RequestParam(name = "buscar", required = false) String buscar) {
        return ejercicios.listar(grupo, dificultad, buscar);
    }

    @GetMapping("/{id}")
    public ResponseEntity<EjercicioDTO> detalle(@PathVariable("id") Long id) {
        return ResponseEntity.of(ejercicios.buscarPorId(id));
    }
}
