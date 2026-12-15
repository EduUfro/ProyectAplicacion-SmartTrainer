package com.smarttrainer.model;
import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "registro_peso", schema = "public", indexes = @Index(name = "idx_registro_peso_usuario_id", columnList = "usuario_id,id"))
public class RegistroPeso {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "usuario_id", nullable = false)
    private Usuario usuario;
    @Column(name = "peso_kg", nullable = false)
    private float pesoKg;
    @Column(name = "registrado_en", nullable = false)
    private Instant registradoEn;
    protected RegistroPeso() {}
    public RegistroPeso(Usuario usuario, float pesoKg, Instant registradoEn) {
        this.usuario = usuario; this.pesoKg = pesoKg; this.registradoEn = registradoEn;
    }
    public Long getId() { return id; }
    public float getPesoKg() { return pesoKg; }
    public Instant getRegistradoEn() { return registradoEn; }
}
