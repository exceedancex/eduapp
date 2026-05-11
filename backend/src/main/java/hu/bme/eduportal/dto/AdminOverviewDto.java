package hu.bme.eduportal.dto;

public record AdminOverviewDto(
        long totalUsers,
        long students,
        long teachers,
        long classes,
        long subjects,
        long classSubjects,
        long grades,
        long finalGrades
) {
}