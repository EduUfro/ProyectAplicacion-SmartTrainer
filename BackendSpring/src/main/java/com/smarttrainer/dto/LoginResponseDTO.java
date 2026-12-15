package com.smarttrainer.dto;

public record LoginResponseDTO(String okono, String token, String tokenType,
                               long expiresIn, UsuarioPerfilDTO usuario) {}
