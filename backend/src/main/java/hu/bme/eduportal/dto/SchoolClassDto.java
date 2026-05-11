package hu.bme.eduportal.dto;

public record SchoolClassDto(Long id, Integer startYear, String classCode, String displayName, long studentCount) {
}