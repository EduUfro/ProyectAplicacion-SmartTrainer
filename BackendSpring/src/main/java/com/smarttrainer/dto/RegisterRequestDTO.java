package com.smarttrainer.dto;

public record RegisterRequestDTO(
        String nombre,
        String email,
        String password,
        float pesoInicial,
        int altura
)
{}
