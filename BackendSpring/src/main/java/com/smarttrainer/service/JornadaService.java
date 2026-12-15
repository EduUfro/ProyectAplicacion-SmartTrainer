package com.smarttrainer.service;
import com.smarttrainer.dto.JornadaDTO;
import com.smarttrainer.dto.JornadaDTO.Serie;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.*;
@Service
public class JornadaService {
    private final JdbcTemplate jdbc;
    public JornadaService(JdbcTemplate jdbc) { this.jdbc = jdbc; }
    private static ResponseStatusException bad() { return new ResponseStatusException(HttpStatus.BAD_REQUEST, "Jornada o series invalidas"); }
    private static void usuario(Long id) { if (id == null) throw new ResponseStatusException(HttpStatus.UNAUTHORIZED); }
    static LocalDate fechaValida(String fecha) {
        try {
            LocalDate d = LocalDate.parse(fecha);
            if (d.getYear() < 2000 || d.getYear() > 2100 || !d.toString().equals(fecha)) throw bad();
            return d;
        } catch (java.time.DateTimeException | NullPointerException e) { throw bad(); }
    }
    static boolean seriesValidas(List<Serie> series) {
        if (series == null || series.isEmpty() || series.size() > 500) return false;
        Map<Long, Set<Integer>> numeros = new HashMap<>();
        for (Serie s : series) {
            if (s == null || s.ejercicioId() == null || s.ejercicioId() <= 0 || s.numeroSerie() == null || s.numeroSerie() < 1 || s.numeroSerie() > 20 ||
                s.repeticiones() == null || s.repeticiones() < 1 || s.repeticiones() > 1000 || s.pesoKg() == null ||
                s.pesoKg().signum() < 0 || s.pesoKg().compareTo(new BigDecimal("999.99")) > 0 || s.pesoKg().stripTrailingZeros().scale() > 2) return false;
            if (!numeros.computeIfAbsent(s.ejercicioId(), k -> new HashSet<>()).add(s.numeroSerie())) return false;
        }
        return numeros.values().stream().allMatch(ns -> Collections.max(ns) == ns.size());
    }
    @Transactional(readOnly = true)
    public List<JornadaDTO> historial(Long id) {
        usuario(id);
        return jdbc.query("""
            SELECT h.fecha_jornada, d.ejercicio_id, d.numero_serie, d.repeticiones, d.peso_levantado
            FROM public.historial_entrenamiento h JOIN public.detalle_serie d ON d.entrenamiento_id = h.id
            WHERE h.usuario_id = ? AND h.fecha_inicio IS NOT NULL
            ORDER BY h.fecha_jornada, d.ejercicio_id, d.numero_serie
            """, rs -> {
                Map<String, List<Serie>> dias = new LinkedHashMap<>();
                while (rs.next()) dias.computeIfAbsent(rs.getDate(1).toLocalDate().toString(), k -> new ArrayList<>())
                    .add(new Serie(rs.getLong(2), rs.getInt(3), rs.getInt(4), rs.getBigDecimal(5)));
                return dias.entrySet().stream().map(e -> new JornadaDTO(e.getKey(), e.getValue())).toList();
            }, id);
    }
    @Transactional
    public JornadaDTO guardar(Long id, String fecha, JornadaDTO dto) {
        usuario(id);
        LocalDate dia = fechaValida(fecha);
        if (dto == null || !fecha.equals(dto.fecha()) || !seriesValidas(dto.series())) throw bad();
        List<Serie> series = List.copyOf(dto.series());
        for (Long ejercicio : series.stream().map(Serie::ejercicioId).distinct().toList()) {
            if (!Boolean.TRUE.equals(jdbc.queryForObject("SELECT EXISTS (SELECT 1 FROM public.ejercicio WHERE id = ?)", Boolean.class, ejercicio))) throw bad();
        }
        Long jornada = jdbc.queryForObject("""
            INSERT INTO public.historial_entrenamiento(usuario_id, fecha_jornada, fecha_inicio, sincronizado)
            VALUES (?, ?, ?, TRUE)
            ON CONFLICT (usuario_id, fecha_jornada) DO UPDATE SET sincronizado = TRUE
            RETURNING id
            """, Long.class, id, java.sql.Date.valueOf(dia), java.sql.Timestamp.valueOf(dia.atStartOfDay()));
        jdbc.update("DELETE FROM public.detalle_serie WHERE entrenamiento_id = ?", jornada);
        for (Serie s : series) jdbc.update("""
            INSERT INTO public.detalle_serie(entrenamiento_id, ejercicio_id, numero_serie, repeticiones, peso_levantado)
            VALUES (?, ?, ?, ?, ?)
            """, jornada, s.ejercicioId(), s.numeroSerie(), s.repeticiones(), s.pesoKg());
        return new JornadaDTO(fecha, series);
    }
}
