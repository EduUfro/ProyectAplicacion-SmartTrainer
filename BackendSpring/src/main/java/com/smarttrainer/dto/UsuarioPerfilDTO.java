package com.smarttrainer.dto;
import com.smarttrainer.model.Usuario;

// Nunca devolver la entidad ni el hash de la contraseña.
public record UsuarioPerfilDTO(Long id, String nombre, String email,
                               float pesoInicial, int altura, float pesoActual,
                               Integer edad, String sexo) {
    public static UsuarioPerfilDTO from(Usuario usuario) {
        return new UsuarioPerfilDTO(usuario.getId(), usuario.getNombre(), usuario.getEmail(),
                usuario.getPeso_inicial_kg(), usuario.getAltura_cm(), usuario.getPesoActualKg(),
                usuario.getEdad(), usuario.getSexo());
    }
}
