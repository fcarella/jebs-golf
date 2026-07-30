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
