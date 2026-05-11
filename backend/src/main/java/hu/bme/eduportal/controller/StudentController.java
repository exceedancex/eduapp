package hu.bme.eduportal.controller;

import hu.bme.eduportal.dto.StudentDashboardDto;
import hu.bme.eduportal.service.EduPortalService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/students")
public class StudentController {

    private final EduPortalService eduPortalService;

    public StudentController(EduPortalService eduPortalService) {
        this.eduPortalService = eduPortalService;
    }

    @GetMapping("/{studentId}/dashboard")
    public StudentDashboardDto dashboard(@PathVariable Long studentId) {
        return eduPortalService.getStudentDashboard(studentId);
    }
}