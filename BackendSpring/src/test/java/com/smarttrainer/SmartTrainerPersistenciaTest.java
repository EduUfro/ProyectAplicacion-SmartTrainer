package com.smarttrainer;

import com.smarttrainer.model.*;
import com.smarttrainer.repository.*;
import jakarta.validation.ConstraintViolation;
import jakarta.validation.ConstraintViolationException;
import jakarta.validation.Validator;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@Transactional
class SmartTrainerPersistenciaTest {

    @Autowired
    private EtiquetaRepository etiquetaRepository;

    @Autowired
    private EjercicioRepository ejercicioRepository;

    @Autowired
    private PlantillaRutinaRepository plantillaRutinaRepository;

    @Autowired
    private RutinaEjercicioRepository rutinaEjercicioRepository;

    @Autowired
    private Validator validator;

    @Test
    void deberiaCargarCatalogoInicialDesdeDataSql() {
        // Caso feliz: verifica que data.sql sembró correctamente las tablas base
        assertTrue(etiquetaRepository.count() >= 14, "Deben existir al menos 14 grupos musculares");
        assertTrue(ejercicioRepository.count() >= 100, "Deben existir al menos 100 ejercicios precargados");

        List<PlantillaRutina> rutinasSistema = plantillaRutinaRepository.findByEsSistemaTrue();
        assertTrue(rutinasSistema.size() >= 3, "Deben existir las 3 rutinas base del sistema");
    }

    @Test
    void deberiaFiltrarEjerciciosPorMusculoDificultadYNombre() {
        // Caso feliz: consultas personalizadas en EjercicioRepository
        List<Ejercicio> pecho = ejercicioRepository.findByEtiquetas_Nombre("Pecho");
        assertFalse(pecho.isEmpty(), "Debe encontrar ejercicios asociados a Pecho");

        List<Ejercicio> principiantes = ejercicioRepository.findByDificultad("Principiante");
        assertFalse(principiantes.isEmpty(), "Debe encontrar ejercicios de dificultad Principiante");

        List<Ejercicio> busquedaTexto = ejercicioRepository.findByNombreContainingIgnoreCase("sentadilla");
        assertFalse(busquedaTexto.isEmpty(), "La búsqueda debe ignorar mayúsculas/minúsculas");

        // Caso borde/error controlado: buscar una etiqueta inexistente devuelve Optional vacío
        Optional<Etiqueta> inexistente = etiquetaRepository.findByNombre("MusculoInexistente123");
        assertTrue(inexistente.isEmpty(), "Una etiqueta que no existe debe retornar Optional.empty()");
    }

    @Test
    void deberiaObtenerEjerciciosDeRutinaOrdenadosYConTresSeries() {
        // Caso feliz: verifica la Rutina 1 (Pecho, Hombro y Tríceps -> 6 ejercicios de 3 series)
        List<RutinaEjercicio> ejerciciosRutina1 =
                rutinaEjercicioRepository.findByPlantillaIdOrderByOrdenEjercicioAsc(1L);

        assertEquals(6, ejerciciosRutina1.size(), "La Rutina 1 debe tener 6 ejercicios");
        assertEquals(1, ejerciciosRutina1.get(0).getOrdenEjercicio());
        assertEquals(3, ejerciciosRutina1.get(0).getSeries(), "Cada ejercicio debe tener 3 series por defecto");
    }

    @Test
    void deberiaRechazarRutinaEjercicioConSeriesInvalidasEnBD() {
        // Caso de error: intentar persistir una rutina con 0 series debe lanzar ConstraintViolationException
        PlantillaRutina plantilla = plantillaRutinaRepository.findById(1L).orElseThrow();
        Ejercicio ejercicio = ejercicioRepository.findById(1L).orElseThrow();

        RutinaEjercicio invalida = new RutinaEjercicio();
        invalida.setPlantilla(plantilla);
        invalida.setEjercicio(ejercicio);
        invalida.setOrdenEjercicio(1);
        invalida.setSeries(0); // Inválido: @Min(1)

        assertThrows(ConstraintViolationException.class, () -> {
            rutinaEjercicioRepository.saveAndFlush(invalida);
        }, "Hibernate debe bloquear registros con menos de 1 serie");
    }

    @Test
    void deberiaValidarCamposObligatoriosYRangosEnEntidades() {
        // Caso de error: valida reglas de negocio en Ejercicio y DetalleSerie antes de persistir
        Ejercicio ejercicioSinNombre = new Ejercicio();
        ejercicioSinNombre.setNombre("");
        ejercicioSinNombre.setDificultad("");

        Set<ConstraintViolation<Ejercicio>> erroresEjercicio = validator.validate(ejercicioSinNombre);
        assertFalse(erroresEjercicio.isEmpty(), "Debe detectar nombre y dificultad en blanco");

        DetalleSerie serieInvalida = new DetalleSerie();
        serieInvalida.setNumeroSerie(0);   // Inválido: @Min(1)
        serieInvalida.setRepeticiones(0);  // Inválido: @Min(1)

        Set<ConstraintViolation<DetalleSerie>> erroresSerie = validator.validate(serieInvalida);
        assertFalse(erroresSerie.isEmpty(), "Debe detectar serie o repeticiones menores a 1");
    }
}
