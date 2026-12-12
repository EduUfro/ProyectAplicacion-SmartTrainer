package com.smarttrainer.repository;

import com.smarttrainer.model.Ejercicio;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface EjercicioRepository extends JpaRepository<Ejercicio, Long> {
    List<Ejercicio> findByDificultad(String dificultad);
    List<Ejercicio> findByEtiquetas_Nombre(String nombreEtiqueta);
    List<Ejercicio> findByNombreContainingIgnoreCase(String nombre);
}