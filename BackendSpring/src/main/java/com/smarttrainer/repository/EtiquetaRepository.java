package com.smarttrainer.repository;

import com.smarttrainer.model.Etiqueta;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface EtiquetaRepository extends JpaRepository<Etiqueta, Long> {
    Optional<Etiqueta> findByNombre(String nombre);
}