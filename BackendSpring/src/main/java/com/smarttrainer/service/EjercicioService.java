package com.smarttrainer.service;

import com.smarttrainer.dto.EjercicioDTO;
import com.smarttrainer.repository.EjercicioRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.text.Normalizer;
import java.util.List;
import java.util.Locale;
import java.util.Optional;

@Service
@Transactional(readOnly = true)
public class EjercicioService {
    private final EjercicioRepository ejercicios;

    public EjercicioService(EjercicioRepository ejercicios) {
        this.ejercicios = ejercicios;
    }

    public List<EjercicioDTO> listar(String grupo, String dificultad, String buscar) {
        String g = normalizar(grupo), d = normalizar(dificultad), b = normalizar(buscar);
        return ejercicios.findAllConEtiquetas().stream()
                .map(EjercicioDTO::from)
                .filter(e -> g.isEmpty() || e.etiquetas().stream().anyMatch(t -> normalizar(t).equals(g)))
                .filter(e -> d.isEmpty() || normalizar(e.dificultad()).equals(d))
                .filter(e -> b.isEmpty() || normalizar(e.nombre()).contains(b))
                .toList();
    }

    public Optional<EjercicioDTO> buscarPorId(Long id) {
        return ejercicios.findConEtiquetasById(id).map(EjercicioDTO::from);
    }

    private static String normalizar(String valor) {
        if (valor == null) return "";
        return Normalizer.normalize(valor.strip(), Normalizer.Form.NFD)
                .replaceAll("\\p{M}+", "").toLowerCase(Locale.ROOT);
    }
}
