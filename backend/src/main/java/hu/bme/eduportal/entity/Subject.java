package hu.bme.eduportal.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "subjects")
public class Subject {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true)
    private String name;

    @Column(length = 2000)
    private String description;

    private String requiredBook;

    @Column(length = 2000)
    private String lessonsDescription;

    protected Subject() {
    }

    public Subject(String name, String description, String requiredBook, String lessonsDescription) {
        this.name = name;
        this.description = description;
        this.requiredBook = requiredBook;
        this.lessonsDescription = lessonsDescription;
    }

    public Long getId() {
        return id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getRequiredBook() {
        return requiredBook;
    }

    public void setRequiredBook(String requiredBook) {
        this.requiredBook = requiredBook;
    }

    public String getLessonsDescription() {
        return lessonsDescription;
    }

    public void setLessonsDescription(String lessonsDescription) {
        this.lessonsDescription = lessonsDescription;
    }
}