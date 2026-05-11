package hu.bme.eduportal.controller;

import hu.bme.eduportal.dto.AdminDashboardDto;
import hu.bme.eduportal.dto.ClassSubjectDto;
import hu.bme.eduportal.dto.CreateClassSubjectRequest;
import hu.bme.eduportal.dto.CreateSchoolClassRequest;
import hu.bme.eduportal.dto.CreateSubjectRequest;
import hu.bme.eduportal.dto.CreateUserRequest;
import hu.bme.eduportal.dto.SchoolClassDto;
import hu.bme.eduportal.dto.SubjectDto;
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
@RequestMapping("/api/admin")
public class AdminController {

    private final EduPortalService eduPortalService;

    public AdminController(EduPortalService eduPortalService) {
        this.eduPortalService = eduPortalService;
    }

    @GetMapping("/dashboard")
    public AdminDashboardDto dashboard(@RequestParam Long adminId) {
        return eduPortalService.getAdminDashboard(adminId);
    }

    @PostMapping("/users")
    public UserDto createUser(@Valid @RequestBody CreateUserRequest request) {
        return eduPortalService.createAdminManagedUser(request);
    }

    @PostMapping("/classes")
    public SchoolClassDto createSchoolClass(@Valid @RequestBody CreateSchoolClassRequest request) {
        return eduPortalService.createSchoolClass(request);
    }

    @PostMapping("/subjects")
    public SubjectDto createSubject(@Valid @RequestBody CreateSubjectRequest request) {
        return eduPortalService.createSubject(request);
    }

    @PostMapping("/class-subjects")
    public ClassSubjectDto createClassSubject(@Valid @RequestBody CreateClassSubjectRequest request) {
        return eduPortalService.createClassSubject(request);
    }
}