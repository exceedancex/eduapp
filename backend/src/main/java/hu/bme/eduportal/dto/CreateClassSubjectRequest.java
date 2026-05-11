package hu.bme.eduportal.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record CreateClassSubjectRequest(
        @NotNull(message = "Actor user id is required.") Long actorUserId,
        @NotNull(message = "School class is required.") Long schoolClassId,
        @NotNull(message = "Subject is required.") Long subjectId,
        @NotNull(message = "Teacher is required.") Long teacherId,
        @NotBlank(message = "School year is required.") String schoolYear
) {
}