package app.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;

@Entity
@Table(name = "hole_scores")
public class HoleScore {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "round_id", nullable = false)
    @JsonIgnore
    private Round round;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hole_id", nullable = false)
    private Hole hole;

    @Column(nullable = false)
    private Integer strokes;

    private Integer putts;

    @Column(name = "fairway_hit")
    private Boolean fairwayHit;

    @Column(name = "gir")
    private Boolean greenInRegulation;

    public HoleScore() {}

    public HoleScore(Round round, Hole hole, Integer strokes, Integer putts, Boolean fairwayHit, Boolean greenInRegulation) {
        this.round = round;
        this.hole = hole;
        this.strokes = strokes;
        this.putts = putts;
        this.fairwayHit = fairwayHit;
        this.greenInRegulation = greenInRegulation;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Round getRound() { return round; }
    public void setRound(Round round) { this.round = round; }
    public Hole getHole() { return hole; }
    public void setHole(Hole hole) { this.hole = hole; }
    public Integer getStrokes() { return strokes; }
    public void setStrokes(Integer strokes) { this.strokes = strokes; }
    public Integer getPutts() { return putts; }
    public void setPutts(Integer putts) { this.putts = putts; }
    public Boolean getFairwayHit() { return fairwayHit; }
    public void setFairwayHit(Boolean fairwayHit) { this.fairwayHit = fairwayHit; }
    public Boolean getGreenInRegulation() { return greenInRegulation; }
    public void setGreenInRegulation(Boolean greenInRegulation) { this.greenInRegulation = greenInRegulation; }
}
