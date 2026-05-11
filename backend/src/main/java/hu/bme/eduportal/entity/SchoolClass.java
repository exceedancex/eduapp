package hu.bme.eduportal.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

@Entity
@Table(
        name = "school_classes",
        uniqueConstraints = @UniqueConstraint(columnNames = {"start_year", "class_code"})
)
public class SchoolClass {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "start_year", nullable = false)
    private Integer startYear;

    @Column(name = "class_code", nullable = false)
    private String classCode;

    @Column(nullable = false)
    private String displayName;

    protected SchoolClass() {
    }

    public SchoolClass(Integer startYear, String classCode) {
        this.startYear = startYear;
        this.classCode = normalizeClassCode(classCode);
        this.displayName = buildDisplayName(this.startYear, this.classCode);
    }

    public Long getId() {
        return id;
    }

    public Integer getStartYear() {
        return startYear;
    }

    public void setStartYear(Integer startYear) {
        this.startYear = startYear;
        this.displayName = buildDisplayName(this.startYear, this.classCode);
    }

    public String getClassCode() {
        return classCode;
    }

    public void setClassCode(String classCode) {
        this.classCode = normalizeClassCode(classCode);
        this.displayName = buildDisplayName(this.startYear, this.classCode);
    }

    public String getDisplayName() {
        return displayName;
    }

    private static String normalizeClassCode(String value) {
        return value == null ? "" : value.trim().toUpperCase();
    }

    private static String buildDisplayName(Integer startYear, String classCode) {
        return startYear + "/" + classCode;
    }
}