package app.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;

@Entity
@Table(name = "tees")
public class Tee {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "course_id", nullable = false)
    @JsonIgnore
    private Course course;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private TeeColor color;

    private Double rating;
    private Integer slope;

    public Tee() {}

    public Tee(Course course, TeeColor color, Double rating, Integer slope) {
        this.course = course;
        this.color = color;
        this.rating = rating;
        this.slope = slope;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Course getCourse() { return course; }
    public void setCourse(Course course) { this.course = course; }
    public TeeColor getColor() { return color; }
    public void setColor(TeeColor color) { this.color = color; }
    public Double getRating() { return rating; }
    public void setRating(Double rating) { this.rating = rating; }
    public Integer getSlope() { return slope; }
    public void setSlope(Integer slope) { this.slope = slope; }
}
