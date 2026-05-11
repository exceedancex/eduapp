package hu.bme.eduportal.config;

import hu.bme.eduportal.entity.AppUser;
import hu.bme.eduportal.entity.ClassSubject;
import hu.bme.eduportal.entity.FinalGrade;
import hu.bme.eduportal.entity.Grade;
import hu.bme.eduportal.entity.Role;
import hu.bme.eduportal.entity.SchoolClass;
import hu.bme.eduportal.entity.StudentProfile;
import hu.bme.eduportal.entity.Subject;
import hu.bme.eduportal.repository.AppUserRepository;
import hu.bme.eduportal.repository.ClassSubjectRepository;
import hu.bme.eduportal.repository.FinalGradeRepository;
import hu.bme.eduportal.repository.GradeRepository;
import hu.bme.eduportal.repository.SchoolClassRepository;
import hu.bme.eduportal.repository.StudentProfileRepository;
import hu.bme.eduportal.repository.SubjectRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

@Configuration
public class SeedDataConfig {

    private static final String PASSWORD = "password";
    private static final String CURRENT_SCHOOL_YEAR = "2025/2026";

    @Bean
    CommandLineRunner seedData(
            AppUserRepository userRepository,
            SchoolClassRepository schoolClassRepository,
            StudentProfileRepository studentProfileRepository,
            SubjectRepository subjectRepository,
            ClassSubjectRepository classSubjectRepository,
            GradeRepository gradeRepository,
            FinalGradeRepository finalGradeRepository,
            PasswordEncoder passwordEncoder
    ) {
        return args -> {
            if (userRepository.count() > 0) {
                return;
            }

            AppUser student = userRepository.save(new AppUser(
                    "Demo Student",
                    "student@demo.hu",
                    passwordEncoder.encode(PASSWORD),
                    Role.STUDENT,
                    true
            ));
            AppUser secondStudent = userRepository.save(new AppUser(
                    "Kiss Petra",
                    "petra.student@demo.hu",
                    passwordEncoder.encode(PASSWORD),
                    Role.STUDENT,
                    true
            ));
            AppUser thirdStudent = userRepository.save(new AppUser(
                    "Nagy Bence",
                    "bence.student@demo.hu",
                    passwordEncoder.encode(PASSWORD),
                    Role.STUDENT,
                    true
            ));
            AppUser teacher = userRepository.save(new AppUser(
                    "Demo Teacher",
                    "teacher@demo.hu",
                    passwordEncoder.encode(PASSWORD),
                    Role.TEACHER,
                    true
            ));
            AppUser secondTeacher = userRepository.save(new AppUser(
                    "History Teacher",
                    "history.teacher@demo.hu",
                    passwordEncoder.encode(PASSWORD),
                    Role.TEACHER,
                    true
            ));
            userRepository.save(new AppUser(
                    "Demo Admin",
                    "admin@demo.hu",
                    passwordEncoder.encode(PASSWORD),
                    Role.ADMIN,
                    true
            ));
            userRepository.save(new AppUser(
                    "Demo Super Admin",
                    "superadmin@demo.hu",
                    passwordEncoder.encode(PASSWORD),
                    Role.SUPER_ADMIN,
                    true
            ));

            SchoolClass class2009c = schoolClassRepository.save(new SchoolClass(2009, "C"));
            SchoolClass class2010a = schoolClassRepository.save(new SchoolClass(2010, "A"));

            studentProfileRepository.save(new StudentProfile(student, class2009c));
            studentProfileRepository.save(new StudentProfile(secondStudent, class2009c));
            studentProfileRepository.save(new StudentProfile(thirdStudent, class2010a));

            Subject mathematics = subjectRepository.save(new Subject(
                    "Mathematics",
                    "Algebra, geometry, and applied problem solving for the current school year.",
                    "Mathematics Workbook 9",
                    "Weekly lessons cover algebraic equations, geometry drills, and graded quizzes."
            ));
            Subject computerScience = subjectRepository.save(new Subject(
                    "Computer Science",
                    "Programming basics, algorithms, and digital literacy.",
                    "Python for Beginners",
                    "Students solve small coding tasks, present projects, and practice algorithmic thinking."
            ));
            Subject history = subjectRepository.save(new Subject(
                    "History",
                    "European and Hungarian history with source analysis.",
                    "History Atlas Volume 1",
                    "Lessons mix lecture, short source analysis, and oral presentations."
            ));
            Subject literature = subjectRepository.save(new Subject(
                    "Literature",
                    "Reading and interpretation of classical and modern texts.",
                    "Hungarian Literature Reader",
                    "Students keep reading journals and write reflective essays."
            ));

            ClassSubject mathAssignment = classSubjectRepository.save(new ClassSubject(
                    class2009c,
                    mathematics,
                    teacher,
                    CURRENT_SCHOOL_YEAR
            ));
            ClassSubject computerScienceAssignment = classSubjectRepository.save(new ClassSubject(
                    class2009c,
                    computerScience,
                    teacher,
                    CURRENT_SCHOOL_YEAR
            ));
            classSubjectRepository.save(new ClassSubject(
                    class2009c,
                    history,
                    secondTeacher,
                    CURRENT_SCHOOL_YEAR
            ));
            classSubjectRepository.save(new ClassSubject(
                    class2010a,
                    literature,
                    secondTeacher,
                    CURRENT_SCHOOL_YEAR
            ));

            gradeRepository.save(new Grade(student, mathAssignment, 5, "Test 1", "Excellent work on equations."));
            gradeRepository.save(new Grade(student, mathAssignment, 4, "Homework", "Solid weekly homework."));
            gradeRepository.save(new Grade(student, computerScienceAssignment, 5, "Project", "Clean program structure and presentation."));
            gradeRepository.save(new Grade(secondStudent, mathAssignment, 3, "Test 1", "Needs more practice with word problems."));
            gradeRepository.save(new Grade(secondStudent, computerScienceAssignment, 4, "Lab", "Good progress in Python basics."));

            finalGradeRepository.save(new FinalGrade(student, mathAssignment, 5, "Year-end result approved."));
        };
    }
}