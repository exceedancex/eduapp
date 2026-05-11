package hu.bme.eduportal.controller;

import hu.bme.eduportal.dto.CreateGradeRequest;
import hu.bme.eduportal.dto.TeacherAssignmentDetailDto;
import hu.bme.eduportal.dto.TeacherAssignmentSummaryDto;
import hu.bme.eduportal.dto.UpsertFinalGradeRequest;
import hu.bme.eduportal.service.EduPortalService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/teachers")
public class TeacherController {

    private final EduPortalService eduPortalService;

    public TeacherController(EduPortalService eduPortalService) {
        this.eduPortalService = eduPortalService;
    }

    @GetMapping("/{teacherId}/assignments")
    public List<TeacherAssignmentSummaryDto> assignments(@PathVariable Long teacherId) {
        return eduPortalService.getTeacherAssignments(teacherId);
    }

    @GetMapping("/{teacherId}/assignments/{classSubjectId}")
    public TeacherAssignmentDetailDto assignmentDetail(
            @PathVariable Long teacherId,
            @PathVariable Long classSubjectId
    ) {
        return eduPortalService.getTeacherAssignmentDetail(teacherId, classSubjectId);
    }

    @PostMapping("/grades")
    public TeacherAssignmentDetailDto createGrade(@Valid @RequestBody CreateGradeRequest request) {
        return eduPortalService.createGrade(request);
    }

    @PutMapping("/final-grades")
    public TeacherAssignmentDetailDto upsertFinalGrade(@Valid @RequestBody UpsertFinalGradeRequest request) {
        return eduPortalService.upsertFinalGrade(request);
    }
}