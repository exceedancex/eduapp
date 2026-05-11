package hu.bme.eduportal.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record CreateGradeRequest(
        @NotNull(message = "Actor user id is required.") Long actorUserId,
        @NotNull(message = "Student id is required.") Long studentId,
        @NotNull(message = "Class subject id is required.") Long classSubjectId,
        @NotNull(message = "Grade value is required.") @Min(value = 1, message = "Grade value must be between 1 and 5.") @Max(value = 5, message = "Grade value must be between 1 and 5.") Integer value,
        @NotBlank(message = "Grade title is required.") String title,
        String comment
) {
}