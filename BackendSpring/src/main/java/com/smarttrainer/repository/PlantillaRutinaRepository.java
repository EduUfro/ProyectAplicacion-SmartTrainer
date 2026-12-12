package com.smarttrainer.repository;

import com.smarttrainer.model.PlantillaRutina;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface PlantillaRutinaRepository extends JpaRepository<PlantillaRutina, Long> {
    List<PlantillaRutina> findByUsuarioId(Long usuarioId);
    List<PlantillaRutina> findByEsSistemaTrue();
}