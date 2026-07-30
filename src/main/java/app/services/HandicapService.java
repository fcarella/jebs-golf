package app.services;

import app.model.Round;
import app.model.HoleScore;
import app.model.Tee;
import org.springframework.stereotype.Service;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

@Service
public class HandicapService {

    /**
     * Calculates the official World Handicap System (WHS) index.
     * Requires at least 3 rounds (54 holes) to establish an index.
     */
    public Double calculateHandicapIndex(List<Round> rounds) {
        if (rounds == null || rounds.size() < 3) {
            return null; // WHS standard minimum requirement
        }

        // Sort rounds by date descending to extract the 20 most recent
        List<Round> sortedRounds = new ArrayList<>(rounds);
        sortedRounds.sort((r1, r2) -> r2.getDate().compareTo(r1.getDate()));

        int numRoundsToConsider = Math.min(sortedRounds.size(), 20);
        List<Double> differentials = new ArrayList<>();

        for (int i = 0; i < numRoundsToConsider; i++) {
            Round round = sortedRounds.get(i);
            Double diff = calculateScoreDifferential(round);
            if (diff != null) {
                differentials.add(diff);
            }
        }

        if (differentials.isEmpty()) {
            return null;
        }

        // Sort differentials ascending to isolate the best scores
        Collections.sort(differentials);

        int count = differentials.size();
        int useCount = 1;
        double adjustment = 0.0;

        // Official WHS Sliding Scale Lookup Table for fewer than 20 scores
        if (count == 3) {
            useCount = 1;
            adjustment = -2.0;
        } else if (count == 4) {
            useCount = 1;
            adjustment = -1.0;
        } else if (count == 5) {
            useCount = 1;
            adjustment = 0.0;
        } else if (count == 6) {
            useCount = 2;
            adjustment = -1.0;
        } else if (count == 7 || count == 8) {
            useCount = 2;
            adjustment = 0.0;
        } else if (count >= 9 && count <= 11) {
            useCount = 3;
            adjustment = 0.0;
        } else if (count >= 12 && count <= 14) {
            useCount = 4;
            adjustment = 0.0;
        } else if (count >= 15 && count <= 16) {
            useCount = 5;
            adjustment = 0.0;
        } else if (count >= 17 && count <= 18) {
            useCount = 6;
            adjustment = 0.0;
        } else if (count == 19) {
            useCount = 7;
            adjustment = 0.0;
        } else { // 20 or more
            useCount = 8;
            adjustment = 0.0;
        }

        double sum = 0;
        for (int i = 0; i < useCount; i++) {
            sum += differentials.get(i);
        }

        double rawIndex = (sum / useCount) + adjustment;

        // Round to the nearest tenth
        double roundedIndex = Math.round(rawIndex * 10.0) / 10.0;

        // Clamp values between a maximum of 54.0 and professional floor of -5.0
        return Math.clamp(roundedIndex, -5.0, 54.0);
    }

    /**
     * Calculates the score differential for a single round of golf
     * Score Differential = (113 / Slope) * (Gross Score - Course Rating)
     */
    public Double calculateScoreDifferential(Round round) {
        Tee tee = round.getTeePlayed();
        if (tee == null || tee.getSlope() == null || tee.getRating() == null) {
            return null;
        }

        List<HoleScore> scores = round.getScores();
        if (scores == null || scores.isEmpty()) {
            return null;
        }

        int grossScore = 0;
        for (HoleScore score : scores) {
            if (score.getStrokes() != null) {
                grossScore += score.getStrokes();
            }
        }

        return (113.0 / tee.getSlope()) * (grossScore - tee.getRating());
    }
}
