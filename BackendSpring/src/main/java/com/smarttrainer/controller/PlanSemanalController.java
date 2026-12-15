package com.smarttrainer.controller;
import com.smarttrainer.dto.PlanSemanalDTO;
import com.smarttrainer.service.PlanSemanalService;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/usuarios/me/plan")
public class PlanSemanalController {
    private final PlanSemanalService planes;
    public PlanSemanalController(PlanSemanalService planes) { this.planes = planes; }
    @GetMapping
    public PlanSemanalDTO consultar(@AuthenticationPrincipal Long id) { return planes.consultar(id); }
    @PutMapping
    public PlanSemanalDTO guardar(@AuthenticationPrincipal Long id, @RequestBody PlanSemanalDTO dto) {
        return planes.guardar(id, dto);
    }
}
