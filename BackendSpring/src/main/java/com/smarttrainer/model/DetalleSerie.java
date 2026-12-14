package com.smarttrainer.model;

import jakarta.persistence.*;
import java.math.BigDecimal;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;

@Entity
@Table(name = "detalle_serie", schema = "public")
public class DetalleSerie {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    @JoinColumn(name = "entrenamiento_id", nullable = false)
    private HistorialEntrenamiento entrenamiento;

    @ManyToOne
    @JoinColumn(name = "ejercicio_id", nullable = false)
    private Ejercicio ejercicio;

    @Column(name = "numero_serie", nullable = false)
    @NotNull
    @Min(value = 1, message = "El número de serie debe ser al menos 1")
    private Integer numeroSerie;

    @Column(name = "peso_levantado", precision = 5, scale = 2, nullable = false)
    @NotNull
    @PositiveOrZero(message = "El peso no puede ser negativo")
    private BigDecimal pesoLevantado;

    @Column(name = "repeticiones", nullable = false)
    @NotNull
    @Min(value = 1, message = "Debe registrar al menos 1 repetición")
    private Integer repeticiones;

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public HistorialEntrenamiento getEntrenamiento() {
        return entrenamiento;
    }

    public void setEntrenamiento(HistorialEntrenamiento entrenamiento) {
        this.entrenamiento = entrenamiento;
    }

    public Ejercicio getEjercicio() {
        return ejercicio;
    }

    public void setEjercicio(Ejercicio ejercicio) {
        this.ejercicio = ejercicio;
    }

    public Integer getNumeroSerie() {
        return numeroSerie;
    }

    public void setNumeroSerie(Integer numeroSerie) {
        this.numeroSerie = numeroSerie;
    }

    public BigDecimal getPesoLevantado() {
        return pesoLevantado;
    }

    public void setPesoLevantado(BigDecimal pesoLevantado) {
        this.pesoLevantado = pesoLevantado;
    }

    public Integer getRepeticiones() {
        return repeticiones;
    }

    public void setRepeticiones(Integer repeticiones) {
        this.repeticiones = repeticiones;
    }
}