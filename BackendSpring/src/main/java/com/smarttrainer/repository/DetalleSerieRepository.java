package com.smarttrainer.repository;

import com.smarttrainer.model.DetalleSerie;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface DetalleSerieRepository extends JpaRepository<DetalleSerie, Long> {
    List<DetalleSerie> findByEntrenamientoIdOrderByNumeroSerieAsc(Long entrenamientoId);
    List<DetalleSerie> findByEjercicioId(Long ejercicioId);
}