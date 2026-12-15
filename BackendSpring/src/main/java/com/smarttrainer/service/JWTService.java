package com.smarttrainer.service;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.JwtParser;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.time.Instant;
import java.util.Base64;
import java.util.Date;

@Service
public class JwtService {
    public static final long EXPIRATION_SECONDS = 3600;
    private static final String ISSUER = "smarttrainer";
    private final SecretKey key;
    private final JwtParser parser;

    public JwtService(@Value("${JWT_SECRET}") String secret) {
        byte[] bytes;
        try {
            bytes = Base64.getDecoder().decode(secret.trim());
        } catch (IllegalArgumentException ex) {
            throw new IllegalArgumentException("JWT_SECRET debe ser Base64 valido");
        }
        if (bytes.length != 32) {
            throw new IllegalArgumentException("JWT_SECRET debe contener 32 bytes aleatorios codificados en Base64");
        }
        key = Keys.hmacShaKeyFor(bytes);
        parser = Jwts.parser().verifyWith(key).requireIssuer(ISSUER).build();
    }

    public String generateToken(Long userId) {
        Instant now = Instant.now();
        return Jwts.builder()
                .issuer(ISSUER)
                .subject(userId.toString())
                .issuedAt(Date.from(now))
                .expiration(Date.from(now.plusSeconds(EXPIRATION_SECONDS)))
                .signWith(key, Jwts.SIG.HS256)
                .compact();
    }

    public Long validateAndGetUserId(String token) {
        Claims claims = parser.parseSignedClaims(token).getPayload();
        if (claims.getExpiration() == null || claims.getSubject() == null) {
            throw new JwtException("Token incompleto");
        }
        long id;

        try {
            id = Long.parseLong(claims.getSubject());
        } catch (NumberFormatException ex) {
            throw new JwtException("Usuario invalido", ex);
        }

        if (id <= 0) {
            throw new JwtException("Usuario invalido");
        }
        return id;
    }


}
