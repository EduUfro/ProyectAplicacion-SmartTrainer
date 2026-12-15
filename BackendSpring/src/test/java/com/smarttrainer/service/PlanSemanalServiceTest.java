//16 tests, validación de los grupos musculares asignados a cada día, consulta de planes existentes y almacenamiento de nuevos planes, rechazo de datos inválidos, planes incompletos y solicitudes sin un usuario autenticado.

package com.smarttrainer.service;

import com.smarttrainer.dto.PlanSemanalDTO;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;

import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.web.server.ResponseStatusException;

import java.util.Arrays;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class PlanSemanalServiceTest {

    @Mock
    private JdbcTemplate jdbc;

    @InjectMocks
    private PlanSemanalService planService;

    private List<String> diasValidos;

    private PlanSemanalDTO plan;

    @BeforeEach
    void setUp() {
        diasValidos = List.of(
                "chest",
                "back",
                "shoulders",
                "arms",
                "core",
                "legs",
                "rest"
        );

        plan = new PlanSemanalDTO(diasValidos);
    }

    @Test
    void validoAceptaSieteGruposCorrectos() {
        assertTrue(PlanSemanalService.valido(diasValidos));
    }

    @Test
    void validoRechazaListaNula() {
        assertFalse(PlanSemanalService.valido(null));
    }

    @Test
    void validoRechazaListaVacia() {
        assertFalse(PlanSemanalService.valido(List.of()));
    }

    @Test
    void validoRechazaMenosDeSieteDias() {
        assertFalse(PlanSemanalService.valido(
                diasValidos.subList(0, 6)
        ));
    }

    @Test
    void validoRechazaMasDeSieteDias() {
        List<String> dias = Arrays.asList(
                "chest", "back", "shoulders",
                "arms", "core", "legs", "rest", "cardio"
        );

        assertFalse(PlanSemanalService.valido(dias));
    }

    @Test
    void validoRechazaGrupoInexistente() {
        List<String> dias = List.of(
                "chest", "back", "shoulders",
                "arms", "core", "legs", "invalid"
        );

        assertFalse(PlanSemanalService.valido(dias));
    }

    @Test
    void validoRechazaGrupoConMayusculas() {
        List<String> dias = List.of(
                "Chest", "back", "shoulders",
                "arms", "core", "legs", "rest"
        );

        assertFalse(PlanSemanalService.valido(dias));
    }

    @Test
    void validoRechazaElementoNulo() {
        List<String> dias = Arrays.asList(
                "chest", "back", "shoulders",
                "arms", "core", "legs", null
        );

        assertFalse(PlanSemanalService.valido(dias));
    }

    @Test
    void consultarRechazaUsuarioNulo() {
        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> planService.consultar(null)
        );

        assertEquals(
                HttpStatus.UNAUTHORIZED,
                exception.getStatusCode()
        );

        verifyNoInteractions(jdbc);
    }

    @Test
    void consultarDevuelvePlanExistente() {
        when(jdbc.query(
                anyString(),
                PlanSemanalServiceTest.<PlanSemanalDTO>anyRowMapper(),
                eq(1L)
        )).thenReturn(List.of(plan));

        PlanSemanalDTO resultado = planService.consultar(1L);

        assertNotNull(resultado);
        assertEquals(diasValidos, resultado.dias());

        verify(jdbc).query(
                contains("SELECT lunes, martes"),
                PlanSemanalServiceTest.<PlanSemanalDTO>anyRowMapper(),
                eq(1L)
        );
    }

    @Test
    void consultarDevuelvePlanVacioCuandoNoExiste() {
        when(jdbc.query(
                anyString(),
                PlanSemanalServiceTest.<PlanSemanalDTO>anyRowMapper(),
                eq(1L)
        )).thenReturn(List.of());

        PlanSemanalDTO resultado = planService.consultar(1L);

        assertNotNull(resultado);
        assertNull(resultado.dias());
    }

    @Test
    void guardarRechazaUsuarioNulo() {
        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> planService.guardar(null, plan)
        );

        assertEquals(
                HttpStatus.UNAUTHORIZED,
                exception.getStatusCode()
        );

        verifyNoInteractions(jdbc);
    }

    @Test
    void guardarRechazaDTONulo() {
        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> planService.guardar(1L, null)
        );

        assertEquals(
                HttpStatus.BAD_REQUEST,
                exception.getStatusCode()
        );

        verifyNoInteractions(jdbc);
    }

    @Test
    void guardarRechazaMenosDeSieteDias() {
        PlanSemanalDTO invalido = new PlanSemanalDTO(
                diasValidos.subList(0, 5)
        );

        assertThrows(
                ResponseStatusException.class,
                () -> planService.guardar(1L, invalido)
        );

        verifyNoInteractions(jdbc);
    }

    @Test
    void guardarRechazaGrupoInvalido() {
        List<String> dias = List.of(
                "chest", "back", "shoulders",
                "arms", "core", "legs", "swimming"
        );

        PlanSemanalDTO invalido = new PlanSemanalDTO(dias);

        assertThrows(
                ResponseStatusException.class,
                () -> planService.guardar(1L, invalido)
        );

        verifyNoInteractions(jdbc);
    }

    @Test
    void guardarPersistePlanSemanal() {
        PlanSemanalDTO resultado =
                planService.guardar(1L, plan);

        assertNotNull(resultado);
        assertEquals(diasValidos, resultado.dias());

        verify(jdbc).update(
                contains("INSERT INTO public.plan_semanal"),
                eq(1L),
                eq("chest"),
                eq("back"),
                eq("shoulders"),
                eq("arms"),
                eq("core"),
                eq("legs"),
                eq("rest")
        );
    }

    @SuppressWarnings("unchecked")
    private static <T> RowMapper<T> anyRowMapper() {
        return any(RowMapper.class);
    }
}

