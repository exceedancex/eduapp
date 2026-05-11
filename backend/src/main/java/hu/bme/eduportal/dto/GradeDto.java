package hu.bme.eduportal.dto;

import java.time.Instant;

public record GradeDto(Long id, int value, String title, String comment, Instant createdAt) {
}