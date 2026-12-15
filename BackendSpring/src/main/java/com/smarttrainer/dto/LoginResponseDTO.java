package com.smarttrainer.dto;

public record LoginResponseDTO(String token, String tokenType,
                               long expiresIn, UsuarioPerfilDTO usuario) {}
