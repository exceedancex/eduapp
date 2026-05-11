package hu.bme.eduportal.repository;

import hu.bme.eduportal.entity.Grade;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface GradeRepository extends JpaRepository<Grade, Long> {

    List<Grade> findByStudentIdAndClassSubjectIdOrderByCreatedAtDesc(Long studentId, Long classSubjectId);

    List<Grade> findByClassSubjectIdOrderByCreatedAtDesc(Long classSubjectId);
}