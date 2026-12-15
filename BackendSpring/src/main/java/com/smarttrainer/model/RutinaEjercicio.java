package com.smarttrainer.model;

import jakarta.persistence.*;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

@Entity
@Table(name = "rutina_ejercicio", schema = "public")
public class RutinaEjercicio {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @NotNull(message = "La plantilla de rutina es obligatoria")
    @ManyToOne
    @JoinColumn(name = "plantilla_id", nullable = false)
    private PlantillaRutina plantilla;

    @NotNull(message = "El ejercicio es obligatorio")
    @ManyToOne
    @JoinColumn(name = "ejercicio_id", nullable = false)
    private Ejercicio ejercicio;

    @Min(value = 1, message = "El orden del ejercicio debe ser mayor o igual a 1")
    @Column(name = "orden_ejercicio")
    private Integer ordenEjercicio;

    @NotNull(message = "La cantidad de series es obligatoria")
    @Min(value = 1, message = "Debe haber al menos 1 serie")
    @Column(name = "series", nullable = false)
    private Integer series = 3;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public PlantillaRutina getPlantilla() { return plantilla; }
    public void setPlantilla(PlantillaRutina plantilla) { this.plantilla = plantilla; }
    public Ejercicio getEjercicio() { return ejercicio; }
    public void setEjercicio(Ejercicio ejercicio) { this.ejercicio = ejercicio; }
    public Integer getOrdenEjercicio() { return ordenEjercicio; }
    public void setOrdenEjercicio(Integer ordenEjercicio) { this.ordenEjercicio = ordenEjercicio; }
    public Integer getSeries() { return series; }
    public void setSeries(Integer series) { this.series = series; }
}