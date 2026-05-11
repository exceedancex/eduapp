package hu.bme.eduportal.dto;

import hu.bme.eduportal.entity.Role;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record CreateUserRequest(
        @NotNull(message = "Actor user id is required.") Long actorUserId,
        @NotBlank(message = "Name is required.") String name,
        @NotBlank(message = "Email is required.") @Email(message = "Email must be valid.") String email,
        @NotBlank(message = "Password is required.") String password,
        @NotNull(message = "Role is required.") Role role,
        Boolean enabled,
        Long schoolClassId
) {
}