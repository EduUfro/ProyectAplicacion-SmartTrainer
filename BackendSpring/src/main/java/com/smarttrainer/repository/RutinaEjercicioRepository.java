package com.smarttrainer.repository;

import com.smarttrainer.model.RutinaEjercicio;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface RutinaEjercicioRepository extends JpaRepository<RutinaEjercicio, Long> {
    List<RutinaEjercicio> findByPlantillaIdOrderByOrdenEjercicioAsc(Long plantillaId);
}