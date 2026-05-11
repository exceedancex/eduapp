package hu.bme.eduportal.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record CreateSubjectRequest(
        @NotNull(message = "Actor user id is required.") Long actorUserId,
        @NotBlank(message = "Subject name is required.") String name,
        String description,
        String requiredBook,
        String lessonsDescription
) {
}