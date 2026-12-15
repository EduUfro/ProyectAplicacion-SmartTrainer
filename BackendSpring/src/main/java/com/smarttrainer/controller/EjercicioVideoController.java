package com.smarttrainer.controller;

import com.smarttrainer.repository.EjercicioRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

@RestController
@RequestMapping("/api/ejercicios")
public class EjercicioVideoController {
    private final EjercicioRepository ejercicios;
    private final Path directorio;

    public EjercicioVideoController(EjercicioRepository ejercicios,
            @Value("${smarttrainer.media.dir:media/ejercicios}") String directorio) {
        this.ejercicios = ejercicios;
        this.directorio = Path.of(directorio).toAbsolutePath().normalize();
    }

    @GetMapping(value = "/{id}/video", produces = "video/mp4")
    public ResponseEntity<Resource> video(@PathVariable("id") Long id) {
        String nombre = ejercicios.findById(id)
                .map(e -> e.getNombreArchivoGif()).orElse("");
        // No aceptar rutas, solo el nombre registrado en PostgreSQL.
        if (!nombre.matches("[A-Za-z0-9_-]+\\.[Mm][Pp]4")) {
            return ResponseEntity.notFound().build();
        }
        try {
            Path raiz = directorio.toRealPath();
            Path archivo = raiz.resolve(nombre).toRealPath();
            if (!archivo.startsWith(raiz) || !Files.isRegularFile(archivo)
                    || !Files.isReadable(archivo) || Files.size(archivo) == 0) {
                return ResponseEntity.notFound().build();
            }
            // Spring MVC gestiona las solicitudes Range del reproductor.
            return ResponseEntity.ok()
                    .contentType(MediaType.parseMediaType("video/mp4"))
                    .cacheControl(CacheControl.noStore())
                    .header("X-Content-Type-Options", "nosniff")
                    .body(new FileSystemResource(archivo));
        } catch (IOException | SecurityException e) {
            return ResponseEntity.notFound().build();
        }
    }
}
