package com.smarttrainer.dto;

import com.smarttrainer.model.Ejercicio;
import com.smarttrainer.model.Etiqueta;
import java.util.Comparator;
import java.util.List;

public record EjercicioDTO(Long id, String nombre, String descripcion,
                           String nombreArchivoGif, String dificultad,
                           List<String> etiquetas) {
    public static EjercicioDTO from(Ejercicio ejercicio) {
        return new EjercicioDTO(ejercicio.getId(), ejercicio.getNombre(),
                ejercicio.getDescripcion(), ejercicio.getNombreArchivoGif(),
                ejercicio.getDificultad(), ejercicio.getEtiquetas().stream()
                    .sorted(Comparator.comparing(Etiqueta::getId))
                    .map(Etiqueta::getNombre).toList());
    }
}
