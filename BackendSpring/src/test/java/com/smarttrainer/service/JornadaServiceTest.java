//34 tests, integridad de las fechas, series, repeticiones y pesos, manejo de datos inválidos, la existencia de ejercicios y almacenamiento de las jornadas y sus series.
package com.smarttrainer.service;

import com.smarttrainer.dto.JornadaDTO;
import com.smarttrainer.dto.JornadaDTO.Serie;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.server.ResponseStatusException;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class JornadaServiceTest {

    @Mock
    private JdbcTemplate jdbc;

    @InjectMocks
    private JornadaService jornadaService;

    private JornadaDTO jornada;

    @BeforeEach
    void setUp() {
        List<Serie> series = List.of(
                serie(10L, 1, 12, "50.00"),
                serie(10L, 2, 10, "55.00"),
                serie(20L, 1, 15, "30.00")
        );

        jornada = new JornadaDTO("2026-12-14", series);
    }

    private Serie serie(
            Long ejercicio,
            Integer numero,
            Integer repeticiones,
            String peso
    ) {
        return new Serie(
                ejercicio,
                numero,
                repeticiones,
                new BigDecimal(peso)
        );
    }

    @Test
    void fechaValidaAceptaFechaCorrecta() {
        LocalDate resultado =
                JornadaService.fechaValida("2026-12-14");

        assertEquals(LocalDate.of(2026, 12, 14), resultado);
    }

    @Test
    void fechaValidaRechazaFechaNula() {
        assertThrows(
                ResponseStatusException.class,
                () -> JornadaService.fechaValida(null)
        );
    }

    @Test
    void fechaValidaRechazaFormatoIncorrecto() {
        assertThrows(
                ResponseStatusException.class,
                () -> JornadaService.fechaValida("14-12-2026")
        );
    }

    @Test
    void fechaValidaRechazaFechaInexistente() {
        assertThrows(
                ResponseStatusException.class,
                () -> JornadaService.fechaValida("2026-02-30")
        );
    }

    @Test
    void fechaValidaRechazaAnioMenorA2000() {
        assertThrows(
                ResponseStatusException.class,
                () -> JornadaService.fechaValida("1999-12-31")
        );
    }

    @Test
    void fechaValidaRechazaAnioMayorA2100() {
        assertThrows(
                ResponseStatusException.class,
                () -> JornadaService.fechaValida("2101-01-01")
        );
    }

    @Test
    void fechaValidaAceptaLimitesDeAnio() {
        assertEquals(
                LocalDate.of(2000, 1, 1),
                JornadaService.fechaValida("2000-01-01")
        );

        assertEquals(
                LocalDate.of(2100, 12, 31),
                JornadaService.fechaValida("2100-12-31")
        );
    }

    @Test
    void seriesValidasAceptaSeriesCorrectas() {
        assertTrue(JornadaService.seriesValidas(jornada.series()));
    }

    @Test
    void seriesValidasRechazaListaNula() {
        assertFalse(JornadaService.seriesValidas(null));
    }

    @Test
    void seriesValidasRechazaListaVacia() {
        assertFalse(JornadaService.seriesValidas(List.of()));
    }

    @Test
    void seriesValidasRechazaMasDe500Series() {
        List<Serie> series = new ArrayList<>();

        for (long i = 1; i <= 501; i++) {
            series.add(serie(i, 1, 10, "20.00"));
        }

        assertFalse(JornadaService.seriesValidas(series));
    }

    @Test
    void seriesValidasAcepta500Series() {
        List<Serie> series = new ArrayList<>();

        for (long i = 1; i <= 500; i++) {
            series.add(serie(i, 1, 10, "20.00"));
        }

        assertTrue(JornadaService.seriesValidas(series));
    }

    @Test
    void seriesValidasRechazaSerieNula() {
        assertFalse(
                JornadaService.seriesValidas(
                        java.util.Arrays.asList((Serie) null)
                )
        );
    }

    @Test
    void seriesValidasRechazaEjercicioNulo() {
        assertFalse(JornadaService.seriesValidas(
                List.of(serie(null, 1, 10, "20.00"))
        ));
    }

    @Test
    void seriesValidasRechazaEjercicioNoPositivo() {
        assertFalse(JornadaService.seriesValidas(
                List.of(serie(0L, 1, 10, "20.00"))
        ));
    }

    @Test
    void seriesValidasRechazaNumeroDeSerieNulo() {
        assertFalse(JornadaService.seriesValidas(
                List.of(serie(1L, null, 10, "20.00"))
        ));
    }

    @Test
    void seriesValidasRechazaNumeroDeSerieFueraDeRango() {
        assertFalse(JornadaService.seriesValidas(
                List.of(serie(1L, 21, 10, "20.00"))
        ));
    }

    @Test
    void seriesValidasRechazaRepeticionesNulas() {
        assertFalse(JornadaService.seriesValidas(
                List.of(serie(1L, 1, null, "20.00"))
        ));
    }

    @Test
    void seriesValidasRechazaRepeticionesFueraDeRango() {
        assertFalse(JornadaService.seriesValidas(
                List.of(serie(1L, 1, 1001, "20.00"))
        ));
    }

    @Test
    void seriesValidasRechazaPesoNulo() {
        assertFalse(JornadaService.seriesValidas(
                List.of(new Serie(1L, 1, 10, null))
        ));
    }

    @Test
    void seriesValidasRechazaPesoNegativo() {
        assertFalse(JornadaService.seriesValidas(
                List.of(serie(1L, 1, 10, "-1.00"))
        ));
    }

    @Test
    void seriesValidasRechazaPesoSuperiorAlMaximo() {
        assertFalse(JornadaService.seriesValidas(
                List.of(serie(1L, 1, 10, "1000.00"))
        ));
    }

    @Test
    void seriesValidasRechazaMasDeDosDecimales() {
        assertFalse(JornadaService.seriesValidas(
                List.of(serie(1L, 1, 10, "20.123"))
        ));
    }

    @Test
    void seriesValidasAceptaPesoConDosDecimales() {
        assertTrue(JornadaService.seriesValidas(
                List.of(serie(1L, 1, 10, "20.99"))
        ));
    }

    @Test
    void seriesValidasRechazaNumerosDeSerieDuplicados() {
        List<Serie> series = List.of(
                serie(1L, 1, 10, "20.00"),
                serie(1L, 1, 12, "25.00")
        );

        assertFalse(JornadaService.seriesValidas(series));
    }

    @Test
    void seriesValidasRechazaNumeracionNoContinua() {
        List<Serie> series = List.of(
                serie(1L, 1, 10, "20.00"),
                serie(1L, 3, 12, "25.00")
        );

        assertFalse(JornadaService.seriesValidas(series));
    }

    @Test
    void seriesValidasAceptaNumeracionContinuaPorEjercicio() {
        List<Serie> series = List.of(
                serie(1L, 1, 10, "20.00"),
                serie(1L, 2, 12, "25.00"),
                serie(2L, 1, 15, "30.00")
        );

        assertTrue(JornadaService.seriesValidas(series));
    }

    @Test
    void guardarRechazaUsuarioNulo() {
        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> jornadaService.guardar(
                        null, "2026-12-14", jornada
                )
        );

        assertEquals(HttpStatus.UNAUTHORIZED, exception.getStatusCode());
        verifyNoInteractions(jdbc);
    }

    @Test
    void guardarRechazaFechaInvalida() {
        assertThrows(
                ResponseStatusException.class,
                () -> jornadaService.guardar(
                        1L, "fecha-invalida", jornada
                )
        );

        verifyNoInteractions(jdbc);
    }

    @Test
    void guardarRechazaDTONulo() {
        assertThrows(
                ResponseStatusException.class,
                () -> jornadaService.guardar(
                        1L, "2026-12-14", null
                )
        );

        verifyNoInteractions(jdbc);
    }

    @Test
    void guardarRechazaFechaDistintaEnDTO() {
        JornadaDTO diferente =
                new JornadaDTO("2026-12-13", jornada.series());

        assertThrows(
                ResponseStatusException.class,
                () -> jornadaService.guardar(
                        1L, "2026-12-14", diferente
                )
        );

        verifyNoInteractions(jdbc);
    }

    @Test
    void guardarRechazaSeriesInvalidas() {
        JornadaDTO invalida = new JornadaDTO(
                "2026-12-14",
                List.of(serie(1L, 1, 10, "-5.00"))
        );

        assertThrows(
                ResponseStatusException.class,
                () -> jornadaService.guardar(
                        1L, "2026-12-14", invalida
                )
        );

        verifyNoInteractions(jdbc);
    }

    @Test
    void guardarRechazaEjercicioInexistente() {
        when(jdbc.queryForObject(
                contains("SELECT EXISTS"),
                eq(Boolean.class),
                eq(10L)
        )).thenReturn(false);

        assertThrows(
                ResponseStatusException.class,
                () -> jornadaService.guardar(
                        1L, "2026-12-14", jornada
                )
        );

        verify(jdbc).queryForObject(
                contains("SELECT EXISTS"),
                eq(Boolean.class),
                eq(10L)
        );

        verify(jdbc, never()).update(anyString(), any(Object[].class));
    }

    @Test
    void guardarPersisteJornadaYSeries() {
        when(jdbc.queryForObject(
                contains("SELECT EXISTS"),
                eq(Boolean.class),
                anyLong()
        )).thenReturn(true);

        when(jdbc.queryForObject(
                contains("INSERT INTO public.historial_entrenamiento"),
                eq(Long.class),
                eq(1L),
                any(java.sql.Date.class),
                any(java.sql.Timestamp.class)
        )).thenReturn(100L);

        JornadaDTO resultado = jornadaService.guardar(
                1L, "2026-12-14", jornada
        );

        assertNotNull(resultado);
        assertEquals("2026-12-14", resultado.fecha());
        assertEquals(3, resultado.series().size());

        verify(jdbc, times(2)).queryForObject(
                contains("SELECT EXISTS"),
                eq(Boolean.class),
                anyLong()
        );

        verify(jdbc).update(
                contains("DELETE FROM public.detalle_serie"),
                eq(100L)
        );

        verify(jdbc, times(3)).update(
                contains("INSERT INTO public.detalle_serie"),
                any(Object[].class)
        );
    }
}
