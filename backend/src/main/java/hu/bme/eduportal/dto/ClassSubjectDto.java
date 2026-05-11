package hu.bme.eduportal.dto;

public record ClassSubjectDto(
        Long id,
        Long schoolClassId,
        String schoolClassDisplayName,
        Long subjectId,
        String subjectName,
        Long teacherId,
        String teacherName,
        String schoolYear
) {
}