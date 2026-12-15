package com.smarttrainer.repository;
import com.smarttrainer.model.RegistroPeso;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface RegistroPesoRepository extends JpaRepository<RegistroPeso, Long> {
    List<RegistroPeso> findTop100ByUsuario_IdOrderByIdDesc(Long usuarioId);
}
