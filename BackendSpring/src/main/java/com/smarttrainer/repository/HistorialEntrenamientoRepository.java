package com.smarttrainer.repository;

import com.smarttrainer.model.HistorialEntrenamiento;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface HistorialEntrenamientoRepository extends JpaRepository<HistorialEntrenamiento, Long> {
    List<HistorialEntrenamiento> findByUsuarioIdOrderByFechaInicioDesc(Long usuarioId);
}