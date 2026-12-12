package com.smarttrainer.model;

import jakarta.persistence.*;
import java.math.BigDecimal;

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
    private Integer numeroSerie;

    @Column(name = "peso_levantado", precision = 5, scale = 2, nullable = false)
    private BigDecimal pesoLevantado;

    @Column(name = "repeticiones", nullable = false)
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