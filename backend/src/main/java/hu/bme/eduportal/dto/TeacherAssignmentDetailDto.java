package hu.bme.eduportal.dto;

import java.util.List;

public record TeacherAssignmentDetailDto(
        Long classSubjectId,
        String schoolClassDisplayName,
        String subjectName,
        String schoolYear,
        String description,
        String requiredBook,
        String lessonsDescription,
        List<TeacherStudentDto> students
) {
}