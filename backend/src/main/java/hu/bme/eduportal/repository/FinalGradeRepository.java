package hu.bme.eduportal.repository;

import hu.bme.eduportal.entity.FinalGrade;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface FinalGradeRepository extends JpaRepository<FinalGrade, Long> {

    Optional<FinalGrade> findByStudentIdAndClassSubjectId(Long studentId, Long classSubjectId);

    List<FinalGrade> findByClassSubjectId(Long classSubjectId);
}