package hu.bme.eduportal.dto;

import java.util.List;

public record StudentSubjectDto(
        Long classSubjectId,
        String subjectName,
        String teacherName,
        String schoolYear,
        String description,
        String requiredBook,
        String lessonsDescription,
        Double averageGrade,
        List<GradeDto> grades,
        Integer finalGrade,
        String finalGradeComment
) {
}