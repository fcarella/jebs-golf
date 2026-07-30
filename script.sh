#!/bin/bash
# Exit immediately if a command exits with a non-zero status
set -e

# Create package directories if they do not exist
echo "Creating model and repository directories..."
mkdir -p src/main/java/app/model
mkdir -p src/main/java/app/repository

# ==========================================
# 1. CREATE MODELS
# ==========================================

echo "Generating app.model.TeeColor..."
cat << 'EOF' > src/main/java/app/model/TeeColor.java
package app.model;

public enum TeeColor {
    ORANGE,
    RED,
    GOLD,
    WHITE,
    BLUE,
    BLACK
}
EOF

echo "Generating app.model.Course..."
cat << 'EOF' > src/main/java/app/model/Course.java
package app.model;

import jakarta.persistence.*;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "courses")
public class Course {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String name;

    private String location;

    @OneToMany(mappedBy = "course", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Hole> holes = new ArrayList<>();

    @OneToMany(mappedBy = "course", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Tee> tees = new ArrayList<>();

    public Course() {}

    public Course(String name, String location) {
        this.name = name;
        this.location = location;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getLocation() {
        return location;
    }

    public void setLocation(String location) {
        this.location = location;
    }

    public List<Hole> getHoles() {
        return holes;
    }

    public void setHoles(List<Hole> holes) {
        this.holes = holes;
    }

    public List<Tee> getTees() {
        return tees;
    }

    public void setTees(List<Tee> tees) {
        this.tees = tees;
    }

    public void addHole(Hole hole) {
        holes.add(hole);
        hole.setCourse(this);
    }

    public void addTee(Tee tee) {
        tees.add(tee);
        tee.setCourse(this);
    }
}
EOF

echo "Generating app.model.Tee..."
cat << 'EOF' > src/main/java/app/model/Tee.java
package app.model;

import jakarta.persistence.*;

@Entity
@Table(name = "tees")
public class Tee {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "course_id", nullable = false)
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

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Course getCourse() {
        return course;
    }

    public void setCourse(Course course) {
        this.course = course;
    }

    public TeeColor getColor() {
        return color;
    }

    public void setColor(TeeColor color) {
        this.color = color;
    }

    public Double getRating() {
        return rating;
    }

    public void setRating(Double rating) {
        this.rating = rating;
    }

    public Integer getSlope() {
        return slope;
    }

    public void setSlope(Integer slope) {
        this.slope = slope;
    }
}
EOF

echo "Generating app.model.Hole..."
cat << 'EOF' > src/main/java/app/model/Hole.java
package app.model;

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

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Course getCourse() {
        return course;
    }

    public void setCourse(Course course) {
        this.course = course;
    }

    public Integer getHoleNumber() {
        return holeNumber;
    }

    public void setHoleNumber(Integer holeNumber) {
        this.holeNumber = holeNumber;
    }

    public Integer getPar() {
        return par;
    }

    public void setPar(Integer par) {
        this.par = par;
    }

    public List<HoleYardage> getYardages() {
        return yardages;
    }

    public void setYardages(List<HoleYardage> yardages) {
        this.yardages = yardages;
    }

    public void addYardage(HoleYardage yardage) {
        yardages.add(yardage);
        yardage.setHole(this);
    }
}
EOF

echo "Generating app.model.HoleYardage..."
cat << 'EOF' > src/main/java/app/model/HoleYardage.java
package app.model;

import jakarta.persistence.*;

@Entity
@Table(name = "hole_yardages")
public class HoleYardage {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hole_id", nullable = false)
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

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Hole getHole() {
        return hole;
    }

    public void setHole(Hole hole) {
        this.hole = hole;
    }

    public Tee getTee() {
        return tee;
    }

    public void setTee(Tee tee) {
        this.tee = tee;
    }

    public Integer getYardage() {
        return yardage;
    }

    public void setYardage(Integer yardage) {
        this.yardage = yardage;
    }

    public Integer getHandicapIndex() {
        return handicapIndex;
    }

    public void setHandicapIndex(Integer handicapIndex) {
        this.handicapIndex = handicapIndex;
    }
}
EOF

echo "Generating app.model.Player..."
cat << 'EOF' > src/main/java/app/model/Player.java
package app.model;

import jakarta.persistence.*;

@Entity
@Table(name = "players")
public class Player {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "first_name", nullable = false)
    private String firstName;

    @Column(name = "last_name", nullable = false)
    private String lastName;

    @Column(unique = true, nullable = false)
    private String email;

    @Column(name = "handicap_index")
    private Double handicapIndex;

    public Player() {}

    public Player(String firstName, String lastName, String email, Double handicapIndex) {
        this.firstName = firstName;
        this.lastName = lastName;
        this.email = email;
        this.handicapIndex = handicapIndex;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getFirstName() {
        return firstName;
    }

    public void setFirstName(String firstName) {
        this.firstName = firstName;
    }

    public String getLastName() {
        return lastName;
    }

    public void setLastName(String lastName) {
        this.lastName = lastName;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public Double getHandicapIndex() {
        return handicapIndex;
    }

    public void setHandicapIndex(Double handicapIndex) {
        this.handicapIndex = handicapIndex;
    }
}
EOF

echo "Generating app.model.Round..."
cat << 'EOF' > src/main/java/app/model/Round.java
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
EOF

echo "Generating app.model.HoleScore..."
cat << 'EOF' > src/main/java/app/model/HoleScore.java
package app.model;

import jakarta.persistence.*;

@Entity
@Table(name = "hole_scores")
public class HoleScore {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "round_id", nullable = false)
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

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Round getRound() {
        return round;
    }

    public void setRound(Round round) {
        this.round = round;
    }

    public Hole getHole() {
        return hole;
    }

    public void setHole(Hole hole) {
        this.hole = hole;
    }

    public Integer getStrokes() {
        return strokes;
    }

    public void setStrokes(Integer strokes) {
        this.strokes = strokes;
    }

    public Integer getPutts() {
        return putts;
    }

    public void setPutts(Integer putts) {
        this.putts = putts;
    }

    public Boolean getFairwayHit() {
        return fairwayHit;
    }

    public void setFairwayHit(Boolean fairwayHit) {
        this.fairwayHit = fairwayHit;
    }

    public Boolean getGreenInRegulation() {
        return greenInRegulation;
    }

    public void setGreenInRegulation(Boolean greenInRegulation) {
        this.greenInRegulation = greenInRegulation;
    }
}
EOF

# ==========================================
# 2. CREATE REPOSITORIES
# ==========================================

echo "Generating Spring Data JPA Repositories..."

cat << 'EOF' > src/main/java/app/repository/CourseRepository.java
package app.repository;

import app.model.Course;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface CourseRepository extends JpaRepository<Course, Long> {
}
EOF

cat << 'EOF' > src/main/java/app/repository/TeeRepository.java
package app.repository;

import app.model.Tee;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface TeeRepository extends JpaRepository<Tee, Long> {
    List<Tee> findByCourseId(Long courseId);
}
EOF

cat << 'EOF' > src/main/java/app/repository/HoleRepository.java
package app.repository;

import app.model.Hole;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface HoleRepository extends JpaRepository<Hole, Long> {
    List<Hole> findByCourseId(Long courseId);
}
EOF

cat << 'EOF' > src/main/java/app/repository/HoleYardageRepository.java
package app.repository;

import app.model.HoleYardage;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface HoleYardageRepository extends JpaRepository<HoleYardage, Long> {
    List<HoleYardage> findByHoleId(Long holeId);
    List<HoleYardage> findByTeeId(Long teeId);
}
EOF

cat << 'EOF' > src/main/java/app/repository/PlayerRepository.java
package app.repository;

import app.model.Player;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.Optional;

@Repository
public interface PlayerRepository extends JpaRepository<Player, Long> {
    Optional<Player> findByEmail(String email);
}
EOF

cat << 'EOF' > src/main/java/app/repository/RoundRepository.java
package app.repository;

import app.model.Round;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface RoundRepository extends JpaRepository<Round, Long> {
    List<Round> findByPlayerId(Long playerId);
}
EOF

cat << 'EOF' > src/main/java/app/repository/HoleScoreRepository.java
package app.repository;

import app.model.HoleScore;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface HoleScoreRepository extends JpaRepository<HoleScore, Long> {
    List<HoleScore> findByRoundId(Long roundId);
}
EOF

echo "Done! All JPA Entity and Repository files generated successfully."