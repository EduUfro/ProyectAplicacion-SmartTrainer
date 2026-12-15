//19 tests, generación y validación de tokens, la integridad de la firma, los datos del usuario y las condiciones de seguridad, rechazo de tokens inválidos, manipulados, expirados o con información incorrecta, validar configuración de la clave secreta.
package com.smarttrainer.service;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import javax.crypto.SecretKey;
import java.util.Base64;
import java.util.Date;

import static org.junit.jupiter.api.Assertions.*;

class JwtServiceTest {

    private static final byte[] SECRET_BYTES = new byte[32];

    private static final String SECRET =
            Base64.getEncoder().encodeToString(SECRET_BYTES);

    private static final String ISSUER = "smarttrainer";

    private JwtService jwtService;
    private SecretKey key;

    @BeforeEach
    void setUp() {
        jwtService = new JwtService(SECRET);
        key = Keys.hmacShaKeyFor(SECRET_BYTES);
    }

    @Test
    void constructorAceptaSecretValido() {
        assertDoesNotThrow(() -> new JwtService(SECRET));
    }

    @Test
    void constructorRechazaSecretBase64Invalido() {
        IllegalArgumentException exception = assertThrows(
                IllegalArgumentException.class,
                () -> new JwtService("%%%")
        );

        assertEquals(
                "JWT_SECRET debe ser Base64 valido",
                exception.getMessage()
        );
    }

    @Test
    void constructorRechazaSecretConMenosDe32Bytes() {
        String secretCorto = Base64.getEncoder()
                .encodeToString(new byte[31]);

        IllegalArgumentException exception = assertThrows(
                IllegalArgumentException.class,
                () -> new JwtService(secretCorto)
        );

        assertEquals(
                "JWT_SECRET debe contener 32 bytes aleatorios codificados en Base64",
                exception.getMessage()
        );
    }

    @Test
    void constructorRechazaSecretConMasDe32Bytes() {
        String secretLargo = Base64.getEncoder()
                .encodeToString(new byte[33]);

        assertThrows(
                IllegalArgumentException.class,
                () -> new JwtService(secretLargo)
        );
    }

    @Test
    void constructorAceptaSecretConEspaciosExternos() {
        assertDoesNotThrow(
                () -> new JwtService("  " + SECRET + "  ")
        );
    }

    @Test
    void generateTokenDevuelveTokenNoNulo() {
        String token = jwtService.generateToken(1L);

        assertNotNull(token);
        assertFalse(token.isBlank());
    }

    @Test
    void generateTokenPermiteRecuperarIdDelUsuario() {
        String token = jwtService.generateToken(25L);

        Long userId = jwtService.validateAndGetUserId(token);

        assertEquals(25L, userId);
    }

    @Test
    void generateTokenIncluyeEmisorCorrecto() {
        String token = jwtService.generateToken(1L);

        Claims claims = Jwts.parser()
                .verifyWith(key)
                .build()
                .parseSignedClaims(token)
                .getPayload();

        assertEquals(ISSUER, claims.getIssuer());
    }

    @Test
    void generateTokenTieneFechaDeExpiracion() {
        String token = jwtService.generateToken(1L);

        Claims claims = Jwts.parser()
                .verifyWith(key)
                .build()
                .parseSignedClaims(token)
                .getPayload();

        assertNotNull(claims.getExpiration());
        assertTrue(claims.getExpiration().after(new Date()));
    }

    @Test
    void validateAndGetUserIdAceptaTokenValido() {
        String token = jwtService.generateToken(100L);

        assertEquals(
                100L,
                jwtService.validateAndGetUserId(token)
        );
    }

    @Test
    void validateAndGetUserIdRechazaTokenManipulado() {
        String token = jwtService.generateToken(1L);
        String manipulado = token.substring(0, token.length() - 2) + "xx";

        assertThrows(
                JwtException.class,
                () -> jwtService.validateAndGetUserId(manipulado)
        );
    }

    @Test
    void validateAndGetUserIdRechazaTokenMalFormado() {
        assertThrows(
                JwtException.class,
                () -> jwtService.validateAndGetUserId("token.invalido")
        );
    }

    @Test
    void validateAndGetUserIdRechazaTokenExpirado() {
        String token = crearToken(
                "1",
                ISSUER,
                new Date(System.currentTimeMillis() - 10000)
        );

        assertThrows(
                JwtException.class,
                () -> jwtService.validateAndGetUserId(token)
        );
    }

    @Test
    void validateAndGetUserIdRechazaEmisorIncorrecto() {
        String token = crearToken(
                "1",
                "otro-emisor",
                new Date(System.currentTimeMillis() + 60000)
        );

        assertThrows(
                JwtException.class,
                () -> jwtService.validateAndGetUserId(token)
        );
    }

    @Test
    void validateAndGetUserIdRechazaTokenSinExpiration() {
        String token = Jwts.builder()
                .issuer(ISSUER)
                .subject("1")
                .signWith(key, Jwts.SIG.HS256)
                .compact();

        assertThrows(
                JwtException.class,
                () -> jwtService.validateAndGetUserId(token)
        );
    }

    @Test
    void validateAndGetUserIdRechazaTokenSinSubject() {
        String token = Jwts.builder()
                .issuer(ISSUER)
                .expiration(new Date(System.currentTimeMillis() + 60000))
                .signWith(key, Jwts.SIG.HS256)
                .compact();

        assertThrows(
                JwtException.class,
                () -> jwtService.validateAndGetUserId(token)
        );
    }

    @Test
    void validateAndGetUserIdRechazaIdNoNumerico() {
        String token = crearToken(
                "abc",
                ISSUER,
                new Date(System.currentTimeMillis() + 60000)
        );

        assertThrows(
                JwtException.class,
                () -> jwtService.validateAndGetUserId(token)
        );
    }

    @Test
    void validateAndGetUserIdRechazaIdCero() {
        String token = crearToken(
                "0",
                ISSUER,
                new Date(System.currentTimeMillis() + 60000)
        );

        assertThrows(
                JwtException.class,
                () -> jwtService.validateAndGetUserId(token)
        );
    }

    @Test
    void validateAndGetUserIdRechazaIdNegativo() {
        String token = crearToken(
                "-1",
                ISSUER,
                new Date(System.currentTimeMillis() + 60000)
        );

        assertThrows(
                JwtException.class,
                () -> jwtService.validateAndGetUserId(token)
        );
    }

    private String crearToken(
            String subject,
            String issuer,
            Date expiration
    ) {
        return Jwts.builder()
                .issuer(issuer)
                .subject(subject)
                .expiration(expiration)
                .signWith(key, Jwts.SIG.HS256)
                .compact();
    }
}
