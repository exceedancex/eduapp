package hu.bme.eduportal.dto;

import java.util.List;

public record AdminDashboardDto(
        AdminOverviewDto overview,
        List<UserDto> students,
        List<UserDto> teachers,
        List<SchoolClassDto> classes,
        List<SubjectDto> subjects,
        List<ClassSubjectDto> classSubjects
) {
}