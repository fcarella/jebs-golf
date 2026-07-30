package app.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;

@Entity
@Table(name = "hole_yardages")
public class HoleYardage {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hole_id", nullable = false)
    @JsonIgnore
    private Hole hole;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "tee_id", nullable = false)
    private Tee tee;

    @Column(nullable = false)
    private Integer yardage;

    @Column(name = "handicap_index")
    private Integer handicapIndex;

    public HoleYardage() {}

    public HoleYardage(Hole hole, Tee tee, Integer yardage, Integer handicapIndex) {
        this.hole = hole;
        this.tee = tee;
        this.yardage = yardage;
        this.handicapIndex = handicapIndex;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Hole getHole() { return hole; }
    public void setHole(Hole hole) { this.hole = hole; }
    public Tee getTee() { return tee; }
    public void setTee(Tee tee) { this.tee = tee; }
    public Integer getYardage() { return yardage; }
    public void setYardage(Integer yardage) { this.yardage = yardage; }
    public Integer getHandicapIndex() { return handicapIndex; }
    public void setHandicapIndex(Integer handicapIndex) { this.handicapIndex = handicapIndex; }
}
