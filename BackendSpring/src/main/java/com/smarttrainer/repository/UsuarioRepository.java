package com.smarttrainer.repository;

import com.smarttrainer.model.Usuario;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface UsuarioRepository
        extends JpaRepository<Usuario, Long> {

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select u from Usuario u where u.id = :id")
    Optional<Usuario> findLockedById(@Param("id") Long id);

    Optional<Usuario> findByEmailAndPasswordHash(
            String email,
            String passwordHash
    );

    Optional<Usuario> findByEmail(
            String email
    );

    long countByEmail(
            String email
    );
}
