package hu.bme.eduportal.dto;

import java.util.List;

public record StudentDashboardDto(
        UserDto user,
        String schoolClassDisplayName,
        String schoolYear,
        List<StudentSubjectDto> subjects
) {
}