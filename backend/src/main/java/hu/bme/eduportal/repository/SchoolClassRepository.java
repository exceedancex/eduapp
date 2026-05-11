package hu.bme.eduportal.repository;

import hu.bme.eduportal.entity.SchoolClass;
import org.springframework.data.jpa.repository.JpaRepository;

public interface SchoolClassRepository extends JpaRepository<SchoolClass, Long> {

    boolean existsByStartYearAndClassCodeIgnoreCase(Integer startYear, String classCode);
}