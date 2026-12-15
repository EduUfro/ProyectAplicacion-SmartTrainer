package com.smarttrainer.dto;
import java.math.BigDecimal;
import java.util.List;
public record JornadaDTO(String fecha, List<Serie> series) {
    public record Serie(Long ejercicioId, Integer numeroSerie, Integer repeticiones, BigDecimal pesoKg) {}
}
