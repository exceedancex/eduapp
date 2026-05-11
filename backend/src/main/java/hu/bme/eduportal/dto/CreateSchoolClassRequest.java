package hu.bme.eduportal.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record CreateSchoolClassRequest(
        @NotNull(message = "Actor user id is required.") Long actorUserId,
        @NotNull(message = "Start year is required.") Integer startYear,
        @NotBlank(message = "Class code is required.") String classCode
) {
}