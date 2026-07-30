package app.model;

import jakarta.persistence.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "rounds")
public class Round {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "player_id", nullable = false)
    private Player player;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "course_id", nullable = false)
    private Course course;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "tee_id", nullable = false)
    private Tee teePlayed;

    @Column(name = "round_date", nullable = false)
    private LocalDate date;

    @OneToMany(mappedBy = "round", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<HoleScore> scores = new ArrayList<>();

    public Round() {}

    public Round(Player player, Course course, Tee teePlayed, LocalDate date) {
        this.player = player;
        this.course = course;
        this.teePlayed = teePlayed;
        this.date = date;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Player getPlayer() {
        return player;
    }

    public void setPlayer(Player player) {
        this.player = player;
    }

    public Course getCourse() {
        return course;
    }

    public void setCourse(Course course) {
        this.course = course;
    }

    public Tee getTeePlayed() {
        return teePlayed;
    }

    public void setTeePlayed(Tee teePlayed) {
        this.teePlayed = teePlayed;
    }

    public LocalDate getDate() {
        return date;
    }

    public void setDate(LocalDate date) {
        this.date = date;
    }

    public List<HoleScore> getScores() {
        return scores;
    }

    public void setScores(List<HoleScore> scores) {
        this.scores = scores;
    }

    public void addScore(HoleScore score) {
        scores.add(score);
        score.setRound(this);
    }
}
