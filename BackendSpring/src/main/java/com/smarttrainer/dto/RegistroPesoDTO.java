package com.smarttrainer.dto;
import com.smarttrainer.model.RegistroPeso;
public record RegistroPesoDTO(Long id, float pesoKg, String registradoEn) {
    public static RegistroPesoDTO from(RegistroPeso r) {
        return new RegistroPesoDTO(r.getId(), r.getPesoKg(), r.getRegistradoEn().toString());
    }
}
