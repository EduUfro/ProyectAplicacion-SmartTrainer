//11 tests, obtención, búsqueda y filtrado de ejercicios, casos borde y nulos
package com.smarttrainer.service;

import com.smarttrainer.dto.EjercicioDTO;
import com.smarttrainer.model.Ejercicio;
import com.smarttrainer.model.Etiqueta;
import com.smarttrainer.repository.EjercicioRepository;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;

import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Optional;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class EjercicioServiceTest {

    @Mock
    private EjercicioRepository ejercicios;

    @InjectMocks
    private EjercicioService ejercicioService;

    private Ejercicio pressBanca;
    private Ejercicio sentadilla;
    private Ejercicio curlBiceps;

    @BeforeEach
    void setUp() {
        pressBanca = crearEjercicio(
                1L, "Press de banca", "Ejercicio de pecho",
                "press.gif", "Intermedio",
                crearEtiqueta(1L, "Pecho")
        );

        sentadilla = crearEjercicio(
                2L, "Sentadilla", "Ejercicio de piernas",
                "sentadilla.gif", "Principiante",
                crearEtiqueta(2L, "Piernas")
        );

        curlBiceps = crearEjercicio(
                3L, "Curl de bíceps", "Ejercicio de brazos",
                "curl.gif", "Intermedio",
                crearEtiqueta(3L, "Brazos")
        );
    }

    @Test
    void listarSinFiltrosDevuelveTodosLosEjercicios() {
        when(ejercicios.findAllConEtiquetas())
                .thenReturn(List.of(pressBanca, sentadilla, curlBiceps));

        List<EjercicioDTO> resultado =
                ejercicioService.listar(null, null, null);

        assertEquals(3, resultado.size());
        verify(ejercicios).findAllConEtiquetas();
    }

    @Test
    void listarFiltraPorGrupoMuscular() {
        when(ejercicios.findAllConEtiquetas())
                .thenReturn(List.of(pressBanca, sentadilla, curlBiceps));

        List<EjercicioDTO> resultado =
                ejercicioService.listar("Pecho", null, null);

        assertEquals(1, resultado.size());
        assertEquals("Press de banca", resultado.get(0).nombre());
    }

    @Test
    void listarFiltraPorDificultad() {
        when(ejercicios.findAllConEtiquetas())
                .thenReturn(List.of(pressBanca, sentadilla, curlBiceps));

        List<EjercicioDTO> resultado =
                ejercicioService.listar(null, "Intermedio", null);

        assertEquals(2, resultado.size());
        assertTrue(resultado.stream()
                .allMatch(e -> e.dificultad().equals("Intermedio")));
    }

    @Test
    void listarBuscaPorNombre() {
        when(ejercicios.findAllConEtiquetas())
                .thenReturn(List.of(pressBanca, sentadilla, curlBiceps));

        List<EjercicioDTO> resultado =
                ejercicioService.listar(null, null, "banca");

        assertEquals(1, resultado.size());
        assertEquals("Press de banca", resultado.get(0).nombre());
    }

    @Test
    void listarCombinaTodosLosFiltros() {
        when(ejercicios.findAllConEtiquetas())
                .thenReturn(List.of(pressBanca, sentadilla, curlBiceps));

        List<EjercicioDTO> resultado =
                ejercicioService.listar("Pecho", "Intermedio", "banca");

        assertEquals(1, resultado.size());
        assertEquals(1L, resultado.get(0).id());
    }

    @Test
    void listarIgnoraMayusculasYTildes() {
        when(ejercicios.findAllConEtiquetas())
                .thenReturn(List.of(pressBanca, sentadilla, curlBiceps));

        List<EjercicioDTO> resultado =
                ejercicioService.listar("PÉCHO", "intermedio", "BÍCEPS");

        assertTrue(resultado.isEmpty());

        List<EjercicioDTO> resultadoCorrecto =
                ejercicioService.listar("PECHO", "INTERMEDIO", "BÁNCA");

        assertEquals(1, resultadoCorrecto.size());
        assertEquals("Press de banca",
                resultadoCorrecto.get(0).nombre());
    }

    @Test
    void listarAceptaParametrosVacios() {
        when(ejercicios.findAllConEtiquetas())
                .thenReturn(List.of(pressBanca, sentadilla, curlBiceps));

        List<EjercicioDTO> resultado =
                ejercicioService.listar("", "", "");

        assertEquals(3, resultado.size());
    }

    @Test
    void listarDevuelveListaVaciaCuandoNoHayCoincidencias() {
        when(ejercicios.findAllConEtiquetas())
                .thenReturn(List.of(pressBanca, sentadilla, curlBiceps));

        List<EjercicioDTO> resultado =
                ejercicioService.listar("Espalda", null, null);

        assertTrue(resultado.isEmpty());
    }

    @Test
    void listarDevuelveListaVaciaCuandoRepositorioNoTieneEjercicios() {
        when(ejercicios.findAllConEtiquetas())
                .thenReturn(List.of());

        List<EjercicioDTO> resultado =
                ejercicioService.listar(null, null, null);

        assertTrue(resultado.isEmpty());
    }

    @Test
    void buscarPorIdDevuelveEjercicioCuandoExiste() {
        when(ejercicios.findConEtiquetasById(1L))
                .thenReturn(Optional.of(pressBanca));

        Optional<EjercicioDTO> resultado =
                ejercicioService.buscarPorId(1L);

        assertTrue(resultado.isPresent());
        assertEquals("Press de banca", resultado.get().nombre());
        assertEquals(1L, resultado.get().id());

        verify(ejercicios).findConEtiquetasById(1L);
    }

    @Test
    void buscarPorIdDevuelveEmptyCuandoNoExiste() {
        when(ejercicios.findConEtiquetasById(99L))
                .thenReturn(Optional.empty());

        Optional<EjercicioDTO> resultado =
                ejercicioService.buscarPorId(99L);

        assertTrue(resultado.isEmpty());
    }

    private Ejercicio crearEjercicio(
            Long id,
            String nombre,
            String descripcion,
            String gif,
            String dificultad,
            Etiqueta etiqueta
    ) {
        Ejercicio ejercicio = new Ejercicio();

        ejercicio.setId(id);
        ejercicio.setNombre(nombre);
        ejercicio.setDescripcion(descripcion);
        ejercicio.setNombreArchivoGif(gif);
        ejercicio.setDificultad(dificultad);
        ejercicio.setEtiquetas(Set.of(etiqueta));

        return ejercicio;
    }

    private Etiqueta crearEtiqueta(Long id, String nombre) {
        Etiqueta etiqueta = new Etiqueta();

        etiqueta.setId(id);
        etiqueta.setNombre(nombre);

        return etiqueta;
    }
}
