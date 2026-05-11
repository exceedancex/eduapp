package hu.bme.eduportal.service;

import hu.bme.eduportal.dto.AdminDashboardDto;
import hu.bme.eduportal.dto.AdminOverviewDto;
import hu.bme.eduportal.dto.ClassSubjectDto;
import hu.bme.eduportal.dto.CreateClassSubjectRequest;
import hu.bme.eduportal.dto.CreateGradeRequest;
import hu.bme.eduportal.dto.CreateSchoolClassRequest;
import hu.bme.eduportal.dto.CreateSubjectRequest;
import hu.bme.eduportal.dto.CreateUserRequest;
import hu.bme.eduportal.dto.GradeDto;
import hu.bme.eduportal.dto.LoginRequest;
import hu.bme.eduportal.dto.SchoolClassDto;
import hu.bme.eduportal.dto.StudentDashboardDto;
import hu.bme.eduportal.dto.StudentSubjectDto;
import hu.bme.eduportal.dto.SubjectDto;
import hu.bme.eduportal.dto.SuperAdminDashboardDto;
import hu.bme.eduportal.dto.TeacherAssignmentDetailDto;
import hu.bme.eduportal.dto.TeacherAssignmentSummaryDto;
import hu.bme.eduportal.dto.TeacherStudentDto;
import hu.bme.eduportal.dto.UpsertFinalGradeRequest;
import hu.bme.eduportal.dto.UserDto;
import hu.bme.eduportal.entity.AppUser;
import hu.bme.eduportal.entity.ClassSubject;
import hu.bme.eduportal.entity.FinalGrade;
import hu.bme.eduportal.entity.Grade;
import hu.bme.eduportal.entity.Role;
import hu.bme.eduportal.entity.SchoolClass;
import hu.bme.eduportal.entity.StudentProfile;
import hu.bme.eduportal.entity.Subject;
import hu.bme.eduportal.exception.ForbiddenOperationException;
import hu.bme.eduportal.exception.ResourceNotFoundException;
import hu.bme.eduportal.repository.AppUserRepository;
import hu.bme.eduportal.repository.ClassSubjectRepository;
import hu.bme.eduportal.repository.FinalGradeRepository;
import hu.bme.eduportal.repository.GradeRepository;
import hu.bme.eduportal.repository.SchoolClassRepository;
import hu.bme.eduportal.repository.StudentProfileRepository;
import hu.bme.eduportal.repository.SubjectRepository;
import org.springframework.data.domain.Sort;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.Comparator;
import java.util.EnumSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@Transactional(readOnly = true)
public class EduPortalService {

    private static final String CURRENT_SCHOOL_YEAR = "2025/2026";

    private final AppUserRepository userRepository;
    private final SchoolClassRepository schoolClassRepository;
    private final StudentProfileRepository studentProfileRepository;
    private final SubjectRepository subjectRepository;
    private final ClassSubjectRepository classSubjectRepository;
    private final GradeRepository gradeRepository;
    private final FinalGradeRepository finalGradeRepository;
    private final PasswordEncoder passwordEncoder;

    public EduPortalService(
            AppUserRepository userRepository,
            SchoolClassRepository schoolClassRepository,
            StudentProfileRepository studentProfileRepository,
            SubjectRepository subjectRepository,
            ClassSubjectRepository classSubjectRepository,
            GradeRepository gradeRepository,
            FinalGradeRepository finalGradeRepository,
            PasswordEncoder passwordEncoder
    ) {
        this.userRepository = userRepository;
        this.schoolClassRepository = schoolClassRepository;
        this.studentProfileRepository = studentProfileRepository;
        this.subjectRepository = subjectRepository;
        this.classSubjectRepository = classSubjectRepository;
        this.gradeRepository = gradeRepository;
        this.finalGradeRepository = finalGradeRepository;
        this.passwordEncoder = passwordEncoder;
    }

    public UserDto login(LoginRequest request) {
        AppUser user = userRepository.findByEmailIgnoreCase(normalizeEmail(request.email()))
                .orElseThrow(() -> new ResourceNotFoundException("Unknown user email."));

        if (!user.isEnabled()) {
            throw new ForbiddenOperationException("This account is disabled.");
        }
        if (!passwordEncoder.matches(request.password(), user.getPasswordHash())) {
            throw new ForbiddenOperationException("Invalid email or password.");
        }

        return toUserDto(user);
    }

    public StudentDashboardDto getStudentDashboard(Long studentId) {
        AppUser student = requireRole(studentId, Role.STUDENT);
        StudentProfile profile = studentProfileRepository.findByUserId(studentId)
                .orElseThrow(() -> new ResourceNotFoundException("Student profile not found."));

        List<ClassSubject> assignments = classSubjectRepository.findBySchoolClassIdAndSchoolYear(
                        profile.getSchoolClass().getId(),
                        CURRENT_SCHOOL_YEAR
                )
                .stream()
                .sorted(Comparator.comparing(item -> item.getSubject().getName()))
                .toList();

        List<StudentSubjectDto> subjects = assignments.stream()
                .map(classSubject -> {
                    List<Grade> grades = gradeRepository.findByStudentIdAndClassSubjectIdOrderByCreatedAtDesc(
                            studentId,
                            classSubject.getId()
                    );
                    FinalGrade finalGrade = finalGradeRepository.findByStudentIdAndClassSubjectId(studentId, classSubject.getId())
                            .orElse(null);
                    return new StudentSubjectDto(
                            classSubject.getId(),
                            classSubject.getSubject().getName(),
                            classSubject.getTeacher().getName(),
                            classSubject.getSchoolYear(),
                            classSubject.getSubject().getDescription(),
                            classSubject.getSubject().getRequiredBook(),
                            classSubject.getSubject().getLessonsDescription(),
                            calculateAverage(grades),
                            grades.stream().map(this::toGradeDto).toList(),
                            finalGrade == null ? null : finalGrade.getValue(),
                            finalGrade == null ? null : finalGrade.getComment()
                    );
                })
                .toList();

        return new StudentDashboardDto(
                toUserDto(student),
                profile.getSchoolClass().getDisplayName(),
                CURRENT_SCHOOL_YEAR,
                subjects
        );
    }

    public List<TeacherAssignmentSummaryDto> getTeacherAssignments(Long teacherId) {
        requireRole(teacherId, Role.TEACHER);
        return classSubjectRepository.findByTeacherIdAndSchoolYear(teacherId, CURRENT_SCHOOL_YEAR)
                .stream()
                .sorted(classSubjectComparator())
                .map(classSubject -> new TeacherAssignmentSummaryDto(
                        classSubject.getId(),
                        classSubject.getSchoolClass().getDisplayName(),
                        classSubject.getSubject().getName(),
                        classSubject.getSchoolYear(),
                        studentProfileRepository.findBySchoolClassId(classSubject.getSchoolClass().getId()).size()
                ))
                .toList();
    }

    public TeacherAssignmentDetailDto getTeacherAssignmentDetail(Long teacherId, Long classSubjectId) {
        AppUser teacher = requireRole(teacherId, Role.TEACHER);
        ClassSubject classSubject = requireClassSubject(classSubjectId);
        ensureTeacherOwnsAssignment(teacher, classSubject);

        return buildTeacherAssignmentDetail(classSubject);
    }

    @Transactional
    public TeacherAssignmentDetailDto createGrade(CreateGradeRequest request) {
        AppUser teacher = requireRole(request.actorUserId(), Role.TEACHER);
        AppUser student = requireRole(request.studentId(), Role.STUDENT);
        ClassSubject classSubject = requireClassSubject(request.classSubjectId());
        ensureTeacherOwnsAssignment(teacher, classSubject);
        ensureStudentBelongsToClass(student, classSubject.getSchoolClass());

        gradeRepository.save(new Grade(
                student,
                classSubject,
                request.value(),
                request.title().trim(),
                blankToNull(request.comment())
        ));

        return buildTeacherAssignmentDetail(classSubject);
    }

    @Transactional
    public TeacherAssignmentDetailDto upsertFinalGrade(UpsertFinalGradeRequest request) {
        AppUser teacher = requireRole(request.actorUserId(), Role.TEACHER);
        AppUser student = requireRole(request.studentId(), Role.STUDENT);
        ClassSubject classSubject = requireClassSubject(request.classSubjectId());
        ensureTeacherOwnsAssignment(teacher, classSubject);
        ensureStudentBelongsToClass(student, classSubject.getSchoolClass());

        FinalGrade finalGrade = finalGradeRepository.findByStudentIdAndClassSubjectId(student.getId(), classSubject.getId())
                .orElseGet(() -> new FinalGrade(student, classSubject, request.value(), blankToNull(request.comment())));
        finalGrade.setValue(request.value());
        finalGrade.setComment(blankToNull(request.comment()));
        finalGrade.setUpdatedAt(Instant.now());
        finalGradeRepository.save(finalGrade);

        return buildTeacherAssignmentDetail(classSubject);
    }

    public AdminDashboardDto getAdminDashboard(Long adminId) {
        requireRole(adminId, Role.ADMIN);

        List<UserDto> students = getUsersByRoles(Set.of(Role.STUDENT));
        List<UserDto> teachers = getUsersByRoles(Set.of(Role.TEACHER));
        List<SchoolClassDto> classes = schoolClassRepository.findAll(Sort.by(Sort.Direction.ASC, "displayName"))
                .stream()
                .map(this::toSchoolClassDto)
                .toList();
        List<SubjectDto> subjects = subjectRepository.findAll(Sort.by(Sort.Direction.ASC, "name"))
                .stream()
                .map(this::toSubjectDto)
                .toList();
        List<ClassSubjectDto> classSubjects = classSubjectRepository.findAll()
                .stream()
                .sorted(classSubjectComparator())
                .map(this::toClassSubjectDto)
                .toList();

        AdminOverviewDto overview = new AdminOverviewDto(
                userRepository.count(),
                userRepository.countByRole(Role.STUDENT),
                userRepository.countByRole(Role.TEACHER),
                schoolClassRepository.count(),
                subjectRepository.count(),
                classSubjectRepository.count(),
                gradeRepository.count(),
                finalGradeRepository.count()
        );

        return new AdminDashboardDto(overview, students, teachers, classes, subjects, classSubjects);
    }

    @Transactional
    public UserDto createAdminManagedUser(CreateUserRequest request) {
        requireRole(request.actorUserId(), Role.ADMIN);
        if (!EnumSet.of(Role.STUDENT, Role.TEACHER).contains(request.role())) {
            throw new IllegalArgumentException("Admins can only create student or teacher accounts.");
        }

        AppUser user = saveUser(request);
        if (request.role() == Role.STUDENT) {
            if (request.schoolClassId() == null) {
                throw new IllegalArgumentException("Student accounts must be assigned to a school class.");
            }
            SchoolClass schoolClass = requireSchoolClass(request.schoolClassId());
            studentProfileRepository.save(new StudentProfile(user, schoolClass));
        } else if (request.schoolClassId() != null) {
            throw new IllegalArgumentException("Only student accounts can receive a school class assignment.");
        }

        return toUserDto(user);
    }

    @Transactional
    public SchoolClassDto createSchoolClass(CreateSchoolClassRequest request) {
        requireRole(request.actorUserId(), Role.ADMIN);
        String classCode = request.classCode().trim().toUpperCase(Locale.ROOT);
        if (schoolClassRepository.existsByStartYearAndClassCodeIgnoreCase(request.startYear(), classCode)) {
            throw new IllegalArgumentException("This school class already exists.");
        }

        SchoolClass schoolClass = schoolClassRepository.save(new SchoolClass(request.startYear(), classCode));
        return toSchoolClassDto(schoolClass);
    }

    @Transactional
    public SubjectDto createSubject(CreateSubjectRequest request) {
        requireRole(request.actorUserId(), Role.ADMIN);
        Subject subject = subjectRepository.save(new Subject(
                request.name().trim(),
                blankToNull(request.description()),
                blankToNull(request.requiredBook()),
                blankToNull(request.lessonsDescription())
        ));
        return toSubjectDto(subject);
    }

    @Transactional
    public ClassSubjectDto createClassSubject(CreateClassSubjectRequest request) {
        requireRole(request.actorUserId(), Role.ADMIN);
        SchoolClass schoolClass = requireSchoolClass(request.schoolClassId());
        Subject subject = subjectRepository.findById(request.subjectId())
                .orElseThrow(() -> new ResourceNotFoundException("Subject not found: " + request.subjectId()));
        AppUser teacher = requireRole(request.teacherId(), Role.TEACHER);
        if (classSubjectRepository.existsBySchoolClassIdAndSubjectIdAndSchoolYear(
                schoolClass.getId(),
                subject.getId(),
                request.schoolYear().trim()
        )) {
            throw new IllegalArgumentException("This subject is already assigned to the selected class for the given school year.");
        }

        ClassSubject classSubject = classSubjectRepository.save(new ClassSubject(
                schoolClass,
                subject,
                teacher,
                request.schoolYear().trim()
        ));
        return toClassSubjectDto(classSubject);
    }

    public SuperAdminDashboardDto getSuperAdminDashboard(Long actorId) {
        requireRole(actorId, Role.SUPER_ADMIN);
        return new SuperAdminDashboardDto(
                getUsersByRoles(Set.of(Role.ADMIN)),
                getUsersByRoles(Set.of(Role.SUPER_ADMIN))
        );
    }

    @Transactional
    public UserDto createPrivilegedUser(CreateUserRequest request) {
        requireRole(request.actorUserId(), Role.SUPER_ADMIN);
        if (!EnumSet.of(Role.ADMIN, Role.SUPER_ADMIN).contains(request.role())) {
            throw new IllegalArgumentException("Super-admins can only create admin or super-admin accounts.");
        }
        if (request.schoolClassId() != null) {
            throw new IllegalArgumentException("Privileged users cannot be assigned to a school class.");
        }

        return toUserDto(saveUser(request));
    }

    private TeacherAssignmentDetailDto buildTeacherAssignmentDetail(ClassSubject classSubject) {
        List<StudentProfile> students = studentProfileRepository.findBySchoolClassId(classSubject.getSchoolClass().getId())
                .stream()
                .sorted(Comparator.comparing(profile -> profile.getUser().getName()))
                .toList();

        List<Grade> allGrades = gradeRepository.findByClassSubjectIdOrderByCreatedAtDesc(classSubject.getId());
        Map<Long, List<Grade>> gradesByStudent = allGrades.stream()
                .collect(Collectors.groupingBy(grade -> grade.getStudent().getId()));
        Map<Long, FinalGrade> finalGradesByStudent = finalGradeRepository.findByClassSubjectId(classSubject.getId())
                .stream()
                .collect(Collectors.toMap(grade -> grade.getStudent().getId(), grade -> grade));

        List<TeacherStudentDto> studentDtos = students.stream()
                .map(profile -> {
                    List<Grade> grades = gradesByStudent.getOrDefault(profile.getUser().getId(), List.of());
                    FinalGrade finalGrade = finalGradesByStudent.get(profile.getUser().getId());
                    return new TeacherStudentDto(
                            profile.getUser().getId(),
                            profile.getUser().getName(),
                            calculateAverage(grades),
                            grades.stream().map(this::toGradeDto).toList(),
                            finalGrade == null ? null : finalGrade.getValue(),
                            finalGrade == null ? null : finalGrade.getComment()
                    );
                })
                .toList();

        return new TeacherAssignmentDetailDto(
                classSubject.getId(),
                classSubject.getSchoolClass().getDisplayName(),
                classSubject.getSubject().getName(),
                classSubject.getSchoolYear(),
                classSubject.getSubject().getDescription(),
                classSubject.getSubject().getRequiredBook(),
                classSubject.getSubject().getLessonsDescription(),
                studentDtos
        );
    }

    private AppUser saveUser(CreateUserRequest request) {
        String email = normalizeEmail(request.email());
        userRepository.findByEmailIgnoreCase(email).ifPresent(existing -> {
            throw new IllegalArgumentException("An account already exists with this email.");
        });

        return userRepository.save(new AppUser(
                request.name().trim(),
                email,
                passwordEncoder.encode(request.password()),
                request.role(),
                request.enabled() == null || request.enabled()
        ));
    }

    private List<UserDto> getUsersByRoles(Set<Role> roles) {
        return userRepository.findByRoleIn(roles)
                .stream()
                .sorted(Comparator.comparing(AppUser::getName))
                .map(this::toUserDto)
                .toList();
    }

    private AppUser requireRole(Long userId, Role requiredRole) {
        return requireRole(userId, new Role[]{requiredRole});
    }

    private AppUser requireRole(Long userId, Role... allowedRoles) {
        AppUser user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found: " + userId));
        if (!user.isEnabled()) {
            throw new ForbiddenOperationException("This account is disabled.");
        }
        Set<Role> acceptedRoles = Set.of(allowedRoles);
        if (!acceptedRoles.contains(user.getRole())) {
            throw new ForbiddenOperationException("This action is not allowed for the current user role.");
        }
        return user;
    }

    private SchoolClass requireSchoolClass(Long schoolClassId) {
        return schoolClassRepository.findById(schoolClassId)
                .orElseThrow(() -> new ResourceNotFoundException("School class not found: " + schoolClassId));
    }

    private ClassSubject requireClassSubject(Long classSubjectId) {
        return classSubjectRepository.findById(classSubjectId)
                .orElseThrow(() -> new ResourceNotFoundException("Class-subject assignment not found: " + classSubjectId));
    }

    private void ensureTeacherOwnsAssignment(AppUser teacher, ClassSubject classSubject) {
        if (!Objects.equals(classSubject.getTeacher().getId(), teacher.getId())) {
            throw new ForbiddenOperationException("This class-subject assignment is not assigned to the current teacher.");
        }
    }

    private void ensureStudentBelongsToClass(AppUser student, SchoolClass schoolClass) {
        StudentProfile profile = studentProfileRepository.findByUserId(student.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Student profile not found."));
        if (!Objects.equals(profile.getSchoolClass().getId(), schoolClass.getId())) {
            throw new IllegalArgumentException("The selected student does not belong to this class.");
        }
    }

    private UserDto toUserDto(AppUser user) {
        String schoolClassDisplayName = user.getRole() == Role.STUDENT
                ? studentProfileRepository.findByUserId(user.getId())
                .map(profile -> profile.getSchoolClass().getDisplayName())
                .orElse(null)
                : null;
        return new UserDto(
                user.getId(),
                user.getName(),
                user.getEmail(),
                user.getRole(),
                user.isEnabled(),
                schoolClassDisplayName
        );
    }

    private SchoolClassDto toSchoolClassDto(SchoolClass schoolClass) {
        long studentCount = studentProfileRepository.findBySchoolClassId(schoolClass.getId()).size();
        return new SchoolClassDto(
                schoolClass.getId(),
                schoolClass.getStartYear(),
                schoolClass.getClassCode(),
                schoolClass.getDisplayName(),
                studentCount
        );
    }

    private SubjectDto toSubjectDto(Subject subject) {
        return new SubjectDto(
                subject.getId(),
                subject.getName(),
                subject.getDescription(),
                subject.getRequiredBook(),
                subject.getLessonsDescription()
        );
    }

    private ClassSubjectDto toClassSubjectDto(ClassSubject classSubject) {
        return new ClassSubjectDto(
                classSubject.getId(),
                classSubject.getSchoolClass().getId(),
                classSubject.getSchoolClass().getDisplayName(),
                classSubject.getSubject().getId(),
                classSubject.getSubject().getName(),
                classSubject.getTeacher().getId(),
                classSubject.getTeacher().getName(),
                classSubject.getSchoolYear()
        );
    }

    private GradeDto toGradeDto(Grade grade) {
        return new GradeDto(
                grade.getId(),
                grade.getValue(),
                grade.getTitle(),
                grade.getComment(),
                grade.getCreatedAt()
        );
    }

    private Double calculateAverage(List<Grade> grades) {
        if (grades.isEmpty()) {
            return null;
        }
        double average = grades.stream().mapToInt(Grade::getValue).average().orElse(0.0);
        return Math.round(average * 10.0) / 10.0;
    }

    private Comparator<ClassSubject> classSubjectComparator() {
        return Comparator.comparing((ClassSubject item) -> item.getSchoolYear(), Comparator.reverseOrder())
                .thenComparing(item -> item.getSchoolClass().getDisplayName())
                .thenComparing(item -> item.getSubject().getName());
    }

    private String normalizeEmail(String email) {
        return email == null ? "" : email.trim().toLowerCase(Locale.ROOT);
    }

    private String blankToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}