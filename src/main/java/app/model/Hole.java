package app.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "holes")
public class Hole {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "course_id", nullable = false)
    @JsonIgnore
    private Course course;

    @Column(name = "hole_number", nullable = false)
    private Integer holeNumber;

    @Column(nullable = false)
    private Integer par;

    @OneToMany(mappedBy = "hole", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<HoleYardage> yardages = new ArrayList<>();

    public Hole() {}

    public Hole(Course course, Integer holeNumber, Integer par) {
        this.course = course;
        this.holeNumber = holeNumber;
        this.par = par;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Course getCourse() { return course; }
    public void setCourse(Course course) { this.course = course; }
    public Integer getHoleNumber() { return holeNumber; }
    public void setHoleNumber(Integer holeNumber) { this.holeNumber = holeNumber; }
    public Integer getPar() { return par; }
    public void setPar(Integer par) { this.par = par; }
    public List<HoleYardage> getYardages() { return yardages; }
    public void setYardages(List<HoleYardage> yardages) { this.yardages = yardages; }
    public void addYardage(HoleYardage yardage) {
        yardages.add(yardage);
        yardage.setHole(this);
    }
}
