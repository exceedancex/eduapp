package hu.bme.eduportal.dto;

import java.util.List;

public record TeacherStudentDto(
        Long studentId,
        String studentName,
        Double averageGrade,
        List<GradeDto> grades,
        Integer finalGrade,
        String finalGradeComment
) {
}