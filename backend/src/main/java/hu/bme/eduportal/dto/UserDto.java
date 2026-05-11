package hu.bme.eduportal.dto;

import hu.bme.eduportal.entity.Role;

public record UserDto(
	Long id,
	String name,
	String email,
	Role role,
	boolean enabled,
	String schoolClassDisplayName
) {
}