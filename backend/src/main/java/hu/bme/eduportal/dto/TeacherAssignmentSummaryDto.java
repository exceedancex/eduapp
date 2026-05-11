package hu.bme.eduportal.dto;

public record TeacherAssignmentSummaryDto(
        Long classSubjectId,
        String schoolClassDisplayName,
        String subjectName,
        String schoolYear,
        int studentCount
) {
}