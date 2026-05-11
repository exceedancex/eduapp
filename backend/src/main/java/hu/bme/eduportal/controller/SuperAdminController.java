package hu.bme.eduportal.controller;

import hu.bme.eduportal.dto.CreateUserRequest;
import hu.bme.eduportal.dto.SuperAdminDashboardDto;
import hu.bme.eduportal.dto.UserDto;
import hu.bme.eduportal.service.EduPortalService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/super-admin")
public class SuperAdminController {

    private final EduPortalService eduPortalService;

    public SuperAdminController(EduPortalService eduPortalService) {
        this.eduPortalService = eduPortalService;
    }

    @GetMapping("/dashboard")
    public SuperAdminDashboardDto dashboard(@RequestParam Long actorId) {
        return eduPortalService.getSuperAdminDashboard(actorId);
    }

    @PostMapping("/users")
    public UserDto createPrivilegedUser(@Valid @RequestBody CreateUserRequest request) {
        return eduPortalService.createPrivilegedUser(request);
    }
}