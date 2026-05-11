package hu.bme.eduportal.repository;

import hu.bme.eduportal.entity.ClassSubject;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ClassSubjectRepository extends JpaRepository<ClassSubject, Long> {

    List<ClassSubject> findBySchoolClassIdAndSchoolYear(Long schoolClassId, String schoolYear);

    List<ClassSubject> findByTeacherIdAndSchoolYear(Long teacherId, String schoolYear);

    boolean existsBySchoolClassIdAndSubjectIdAndSchoolYear(Long schoolClassId, Long subjectId, String schoolYear);
}