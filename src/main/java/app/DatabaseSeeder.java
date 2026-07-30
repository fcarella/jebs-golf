package app;

import app.model.*;
import app.repository.*;
import com.github.javafaker.Faker;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.*;
import java.util.concurrent.TimeUnit;

@Component
public class DatabaseSeeder implements CommandLineRunner {

    private final CourseRepository courseRepository;
    private final TeeRepository teeRepository;
    private final HoleRepository holeRepository;
    private final HoleYardageRepository holeYardageRepository;
    private final PlayerRepository playerRepository;
    private final RoundRepository roundRepository;
    private final HoleScoreRepository holeScoreRepository;
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    public DatabaseSeeder(
            CourseRepository courseRepository,
            TeeRepository teeRepository,
            HoleRepository holeRepository,
            HoleYardageRepository holeYardageRepository,
            PlayerRepository playerRepository,
            RoundRepository roundRepository,
            HoleScoreRepository holeScoreRepository,
            UserRepository userRepository,
            PasswordEncoder passwordEncoder) {
        this.courseRepository = courseRepository;
        this.teeRepository = teeRepository;
        this.holeRepository = holeRepository;
        this.holeYardageRepository = holeYardageRepository;
        this.playerRepository = playerRepository;
        this.roundRepository = roundRepository;
        this.holeScoreRepository = holeScoreRepository;
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    @Transactional
    public void run(String... args) throws Exception {
        // 1. Seed Security User Accounts
        if (userRepository.count() == 0) {
            userRepository.save(new UserEntity("admin", passwordEncoder.encode("admin"), "ADMIN"));
            userRepository.save(new UserEntity("user", passwordEncoder.encode("user"), "USER"));
            System.out.println(">> Seeded Users: admin/admin, user/user");
        }

        // 2. Check if course already seeded
        if (courseRepository.count() > 0) {
            System.out.println("Database already seeded. Skipping seeder...");
            return;
        }

        System.out.println("Starting database seeding for Crimson Ridge with Combo Tees...");

        Course course = new Course("Crimson Ridge Golf Club", "Sault Ste. Marie, ON");
        course = courseRepository.save(course);

        // Define 7 official play configurations with exact course ratings and slope indexes
        Tee goldTee = new Tee(course, TeeColor.GOLD, 73.9, 143);
        Tee goldBlueTee = new Tee(course, TeeColor.GOLD_BLUE, 72.7, 139);
        Tee blueTee = new Tee(course, TeeColor.BLUE, 71.9, 135);
        Tee blueWhiteTee = new Tee(course, TeeColor.BLUE_WHITE, 71.0, 131);
        Tee whiteTee = new Tee(course, TeeColor.WHITE, 69.7, 125);
        Tee whiteRedTee = new Tee(course, TeeColor.WHITE_RED, 68.0, 118);
        Tee redTee = new Tee(course, TeeColor.RED, 66.2, 114);

        goldTee = teeRepository.save(goldTee);
        goldBlueTee = teeRepository.save(goldBlueTee);
        blueTee = teeRepository.save(blueTee);
        blueWhiteTee = teeRepository.save(blueWhiteTee);
        whiteTee = teeRepository.save(whiteTee);
        whiteRedTee = teeRepository.save(whiteRedTee);
        redTee = teeRepository.save(redTee);

        course.addTee(goldTee);
        course.addTee(goldBlueTee);
        course.addTee(blueTee);
        course.addTee(blueWhiteTee);
        course.addTee(whiteTee);
        course.addTee(whiteRedTee);
        course.addTee(redTee);

        // Authentic hole-by-hole setup
        int[] pars = {4, 5, 3, 4, 4, 4, 3, 5, 4, 5, 4, 4, 4, 3, 4, 4, 3, 5};
        int[] handicaps = {1, 13, 5, 11, 9, 17, 7, 3, 15, 16, 18, 4, 2, 14, 8, 6, 12, 10};

        // Real Crimson Ridge Scorecard Distances for all 7 layouts
        int[] goldY = {390, 568, 195, 430, 412, 380, 201, 511, 351, 515, 285, 391, 433, 191, 415, 408, 151, 583};
        int[] goldBlueY = {370, 568, 180, 406, 412, 380, 181, 511, 351, 515, 285, 366, 394, 191, 398, 390, 151, 550};
        int[] blueY = {370, 551, 180, 406, 373, 371, 181, 487, 329, 510, 277, 366, 394, 167, 398, 390, 133, 550};
        int[] blueWhiteY = {330, 551, 163, 368, 373, 371, 158, 487, 329, 510, 277, 345, 358, 167, 370, 380, 133, 540};
        int[] whiteY = {330, 513, 163, 368, 350, 330, 158, 423, 303, 485, 251, 345, 358, 151, 370, 380, 121, 540};
        int[] whiteRedY = {265, 513, 133, 338, 350, 330, 140, 423, 303, 485, 251, 303, 340, 151, 335, 315, 121, 458};
        int[] redY = {265, 453, 133, 338, 330, 285, 140, 393, 253, 443, 230, 303, 340, 136, 335, 315, 114, 458};

        List<Hole> holes = new ArrayList<>();
        for (int i = 0; i < 18; i++) {
            Hole hole = new Hole(course, i + 1, pars[i]);
            hole = holeRepository.save(hole);
            course.addHole(hole);

            // Create precise HoleYardage entities mapping to all 7 tees
            HoleYardage yGold = new HoleYardage(hole, goldTee, goldY[i], handicaps[i]);
            HoleYardage yGoldBlue = new HoleYardage(hole, goldBlueTee, goldBlueY[i], handicaps[i]);
            HoleYardage yBlue = new HoleYardage(hole, blueTee, blueY[i], handicaps[i]);
            HoleYardage yBlueWhite = new HoleYardage(hole, blueWhiteTee, blueWhiteY[i], handicaps[i]);
            HoleYardage yWhite = new HoleYardage(hole, whiteTee, whiteY[i], handicaps[i]);
            HoleYardage yWhiteRed = new HoleYardage(hole, whiteRedTee, whiteRedY[i], handicaps[i]);
            HoleYardage yRed = new HoleYardage(hole, redTee, redY[i], handicaps[i]);

            holeYardageRepository.save(yGold);
            holeYardageRepository.save(yGoldBlue);
            holeYardageRepository.save(yBlue);
            holeYardageRepository.save(yBlueWhite);
            holeYardageRepository.save(yWhite);
            holeYardageRepository.save(yWhiteRed);
            holeYardageRepository.save(yRed);

            hole.addYardage(yGold);
            hole.addYardage(yGoldBlue);
            hole.addYardage(yBlue);
            hole.addYardage(yBlueWhite);
            hole.addYardage(yWhite);
            hole.addYardage(yWhiteRed);
            hole.addYardage(yRed);

            holes.add(hole);
        }

        courseRepository.save(course);

        // Generate Players
        Faker faker = new Faker();
        List<Player> players = new ArrayList<>();
        for (int i = 0; i < 8; i++) {
            String firstName = faker.name().firstName();
            String lastName = faker.name().lastName();
            String email = (firstName.toLowerCase() + "." + lastName.toLowerCase() + "@example.com")
                    .replaceAll("[^a-zA-Z0-9.@-]", "");

            double handicap = Math.round(faker.number().randomDouble(1, 0, 36) * 10) / 10.0;

            Player player = new Player(firstName, lastName, email, handicap);
            players.add(playerRepository.save(player));
        }

        Random random = new Random();

        // Assign players to realistic tees and simulate rounds
        for (Player player : players) {
            Tee preferredTee;
            double hcp = player.getHandicapIndex();
            if (hcp < 5.0) {
                preferredTee = random.nextBoolean() ? goldTee : goldBlueTee;
            } else if (hcp < 12.0) {
                preferredTee = random.nextBoolean() ? blueTee : blueWhiteTee;
            } else if (hcp < 20.0) {
                preferredTee = random.nextBoolean() ? whiteTee : whiteRedTee;
            } else {
                preferredTee = redTee;
            }

            int roundsPlayed = 2 + random.nextInt(3);
            for (int r = 0; r < roundsPlayed; r++) {
                Date dateInPast = faker.date().past(365, TimeUnit.DAYS);
                LocalDate roundDate = dateInPast.toInstant()
                        .atZone(ZoneId.systemDefault())
                        .toLocalDate();

                Round round = new Round(player, course, preferredTee, roundDate);
                round = roundRepository.save(round);

                for (Hole hole : holes) {
                    int par = hole.getPar();
                    int holeIndex = handicaps[hole.getHoleNumber() - 1];

                    int allocatedStrokes = 0;
                    if (hcp >= holeIndex) {
                        allocatedStrokes++;
                    }
                    if (hcp - 18 >= holeIndex) {
                        allocatedStrokes++;
                    }

                    int expectedScore = par + allocatedStrokes;

                    double probability = random.nextDouble();
                    int scoreVariance;
                    if (probability < 0.03) {
                        scoreVariance = -2;
                    } else if (probability < 0.20) {
                        scoreVariance = -1;
                    } else if (probability < 0.60) {
                        scoreVariance = 0;
                    } else if (probability < 0.82) {
                        scoreVariance = 1;
                    } else if (probability < 0.94) {
                        scoreVariance = 2;
                    } else {
                        scoreVariance = 3;
                    }

                    int strokes = expectedScore + scoreVariance;
                    if (strokes < par - 2) {
                        strokes = par - 2;
                    }
                    if (strokes < 1) {
                        strokes = 1;
                    }

                    int putts;
                    if (strokes <= par - 2) {
                        putts = (random.nextDouble() < 0.8) ? 1 : 2;
                    } else if (strokes == par - 1) {
                        putts = (random.nextDouble() < 0.5) ? 1 : 2;
                    } else {
                        double puttProbability = random.nextDouble();
                        if (puttProbability < 0.15) putts = 1;
                        else if (puttProbability < 0.80) putts = 2;
                        else putts = 3;
                    }

                    Boolean fairwayHit = null;
                    if (par > 3) {
                        fairwayHit = random.nextDouble() < 0.55;
                    }

                    boolean gir = (strokes - putts) <= (par - 2);

                    HoleScore holeScore = new HoleScore(round, hole, strokes, putts, fairwayHit, gir);
                    holeScoreRepository.save(holeScore);
                    round.addScore(holeScore);
                }
                roundRepository.save(round);
            }
        }

        System.out.println("Crimson Ridge course layouts & scores fully seeded with combo configurations!");
    }
}