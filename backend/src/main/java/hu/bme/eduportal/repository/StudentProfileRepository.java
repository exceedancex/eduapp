package hu.bme.eduportal.repository;

import hu.bme.eduportal.entity.StudentProfile;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface StudentProfileRepository extends JpaRepository<StudentProfile, Long> {

    Optional<StudentProfile> findByUserId(Long userId);

    List<StudentProfile> findBySchoolClassId(Long schoolClassId);

    boolean existsByUserId(Long userId);
}