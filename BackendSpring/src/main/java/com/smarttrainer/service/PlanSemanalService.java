package com.smarttrainer.service;

import com.smarttrainer.dto.PlanSemanalDTO;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import java.util.List;
import java.util.Set;

@Service
public class PlanSemanalService {
    private static final Set<String> GRUPOS = Set.of("chest", "back", "shoulders", "arms", "core", "legs", "cardio", "rest");
    private final JdbcTemplate jdbc;
    public PlanSemanalService(JdbcTemplate jdbc) { this.jdbc = jdbc; }
    static boolean valido(List<String> dias) {
        return dias != null && dias.size() == 7 && dias.stream().allMatch(d -> d != null && GRUPOS.contains(d));
    }
    private static void verificarUsuario(Long id) {
        if (id == null) throw new ResponseStatusException(HttpStatus.UNAUTHORIZED);
    }
    @Transactional(readOnly = true)
    public PlanSemanalDTO consultar(Long id) {
        verificarUsuario(id);
        List<PlanSemanalDTO> resultado = jdbc.query("""
            SELECT lunes, martes, miercoles, jueves, viernes, sabado, domingo
            FROM public.plan_semanal WHERE usuario_id = ?
            """, (rs, n) -> new PlanSemanalDTO(List.of(rs.getString(1), rs.getString(2),
                rs.getString(3), rs.getString(4), rs.getString(5), rs.getString(6), rs.getString(7))), id);
        return resultado.isEmpty() ? new PlanSemanalDTO(null) : resultado.getFirst();
    }
    @Transactional
    public PlanSemanalDTO guardar(Long id, PlanSemanalDTO dto) {
        verificarUsuario(id);
        if (dto == null || !valido(dto.dias())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Se requieren siete grupos validos de lunes a domingo");
        }
        List<String> dias = List.copyOf(dto.dias());
        jdbc.update("""
            INSERT INTO public.plan_semanal (usuario_id, lunes, martes, miercoles, jueves, viernes, sabado, domingo)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT (usuario_id) DO UPDATE SET
                lunes = EXCLUDED.lunes, martes = EXCLUDED.martes, miercoles = EXCLUDED.miercoles,
                jueves = EXCLUDED.jueves, viernes = EXCLUDED.viernes, sabado = EXCLUDED.sabado,
                domingo = EXCLUDED.domingo, actualizado_en = CURRENT_TIMESTAMP
            """, id, dias.get(0), dias.get(1), dias.get(2), dias.get(3), dias.get(4), dias.get(5), dias.get(6));
        return new PlanSemanalDTO(dias);
    }
}
