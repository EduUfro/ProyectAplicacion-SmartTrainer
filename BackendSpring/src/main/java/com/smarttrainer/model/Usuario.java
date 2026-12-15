package com.smarttrainer.model;

import jakarta.persistence.*;

import java.time.LocalDate;

@Entity
@Table(name = "usuario", schema = "public")
public class Usuario {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "nombre", nullable = false)
    private String nombre;

    @Column(name = "email", unique = true, nullable = false)
    private String email;

    @Column(name = "password_hash", nullable = false)
    private String passwordHash;

    @Column(name = "peso_inicial_kg", nullable = false)
    private float peso_inicial_kg;

    @Column(name = "altura_cm", nullable = false)
    private int altura_cm;

    @Column(name = "fecha_registro", nullable = false)
    private LocalDate fecha_registro;

    @Column(name = "peso_actual_kg")
    private Float pesoActualKg;

    @Column(name = "edad")
    private Integer edad;

    @Column(name = "sexo", length = 16)
    private String sexo;

    public float getPesoActualKg() { return pesoActualKg == null ? peso_inicial_kg : pesoActualKg; }
    public void setPesoActualKg(float peso) { this.pesoActualKg = peso; }
    public Integer getEdad() { return edad; }
    public void setEdad(Integer edad) { this.edad = edad; }
    public String getSexo() { return sexo; }
    public void setSexo(String sexo) { this.sexo = sexo; }

    public void setId(Long id) {
        this.id = id;
    }

    public Long getId() { return id; }

    public float getPeso_inicial_kg() { return peso_inicial_kg; }

    public int getAltura_cm() { return altura_cm; }

    public String getEmail() {
        return email;
    }

    public String getPasswordHash() {
        return passwordHash;
    }

    public String getNombre() {
        return nombre;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public void setPasswordHash(String passwordHash) {
        this.passwordHash = passwordHash;
    }

    public void setPeso_inicial_kg(float peso_inicial_kg) { this.peso_inicial_kg =peso_inicial_kg;}

    public void setAltura_cm(int altura_cm) { this.altura_cm = altura_cm;}

    public  void setFecha_registro(LocalDate fecha_registro) {this.fecha_registro = fecha_registro;}
}
