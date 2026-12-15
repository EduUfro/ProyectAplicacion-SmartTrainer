package com.smarttrainer.repository;

import com.smarttrainer.model.Ejercicio;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface EjercicioRepository extends JpaRepository<Ejercicio, Long> {
    List<Ejercicio> findByDificultad(String dificultad);
    List<Ejercicio> findByEtiquetas_Nombre(String nombreEtiqueta);
    List<Ejercicio> findByNombreContainingIgnoreCase(String nombre);
    @Query("select distinct e from Ejercicio e left join fetch e.etiquetas order by e.id")
    List<Ejercicio> findAllConEtiquetas();

    @Query("select distinct e from Ejercicio e left join fetch e.etiquetas where e.id = :id")
    Optional<Ejercicio> findConEtiquetasById(@Param("id") Long id);
}
