package com.smarttrainer.dto;

public record RegisterRequestDTO(String nombre, String email, String password,
                                 float pesoInicial, int altura, Integer edad, String sexo) {
    public RegisterRequestDTO(String nombre, String email, String password, float pesoInicial, int altura) {
        this(nombre, email, password, pesoInicial, altura, null, null);
    }
}
