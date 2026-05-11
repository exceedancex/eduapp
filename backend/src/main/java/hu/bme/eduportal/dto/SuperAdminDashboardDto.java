package hu.bme.eduportal.dto;

import java.util.List;

public record SuperAdminDashboardDto(List<UserDto> admins, List<UserDto> superAdmins) {
}