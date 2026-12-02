package com.smarttrainer.repository;

import com.smarttrainer.model.Usuario;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface UsuarioRepository
        extends JpaRepository<Usuario, Long> {

    Optional<Usuario> findByEmailAndPasswordHash(
            String email,
            String passwordHash
    );

    Optional<Usuario> findByEmail(
            String email
    );
}
