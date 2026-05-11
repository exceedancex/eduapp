package hu.bme.eduportal.controller;

import hu.bme.eduportal.dto.LoginRequest;
import hu.bme.eduportal.dto.UserDto;
import hu.bme.eduportal.service.EduPortalService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final EduPortalService eduPortalService;

    public AuthController(EduPortalService eduPortalService) {
        this.eduPortalService = eduPortalService;
    }

    @PostMapping("/login")
    public UserDto login(@Valid @RequestBody LoginRequest request) {
        return eduPortalService.login(request);
    }
}