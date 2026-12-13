package com.smarttrainer.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "historial_entrenamiento", schema = "public")
public class HistorialEntrenamiento {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    @JoinColumn(name = "usuario_id", nullable = false)
    private Usuario usuario;

    @ManyToOne
    @JoinColumn(name = "plantilla_id")
    private PlantillaRutina plantilla;

    @Column(name = "fecha_inicio")
    private LocalDateTime fechaInicio = LocalDateTime.now();

    @Column(name = "tiempo_total_minutos")
    private Integer tiempoTotalMinutos;

    @Column(name = "calorias_quemadas")
    private Integer caloriasQuemadas;

    @Column(name = "frecuencia_cardiaca_promedio")
    private Integer frecuenciaCardiacaPromedio;

    @Column(name = "sincronizado")
    private Boolean sincronizado = true;

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Usuario getUsuario() {
        return usuario;
    }

    public void setUsuario(Usuario usuario) {
        this.usuario = usuario;
    }

    public PlantillaRutina getPlantilla() {
        return plantilla;
    }

    public void setPlantilla(PlantillaRutina plantilla) {
        this.plantilla = plantilla;
    }

    public LocalDateTime getFechaInicio() {
        return fechaInicio;
    }

    public void setFechaInicio(LocalDateTime fechaInicio) {
        this.fechaInicio = fechaInicio;
    }

    public Integer getTiempoTotalMinutos() {
        return tiempoTotalMinutos;
    }

    public void setTiempoTotalMinutos(Integer tiempoTotalMinutos) {
        this.tiempoTotalMinutos = tiempoTotalMinutos;
    }

    public Integer getCaloriasQuemadas() {
        return caloriasQuemadas;
    }

    public void setCaloriasQuemadas(Integer caloriasQuemadas) {
        this.caloriasQuemadas = caloriasQuemadas;
    }

    public Integer getFrecuenciaCardiacaPromedio() {
        return frecuenciaCardiacaPromedio;
    }

    public void setFrecuenciaCardiacaPromedio(Integer frecuenciaCardiacaPromedio) {
        this.frecuenciaCardiacaPromedio = frecuenciaCardiacaPromedio;
    }

    public Boolean getSincronizado() {
        return sincronizado;
    }

    public void setSincronizado(Boolean sincronizado) {
        this.sincronizado = sincronizado;
    }
}