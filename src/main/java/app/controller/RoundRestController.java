package app.controller;

import app.model.Round;
import app.model.Player;
import app.model.HoleScore;
import app.repository.RoundRepository;
import app.repository.PlayerRepository;
import app.services.HandicapService;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/rest/rounds")
@CrossOrigin(origins = "*")
public class RoundRestController {
    private final RoundRepository repository;
    private final PlayerRepository playerRepository;
    private final HandicapService handicapService;

    public RoundRestController(
            RoundRepository repository,
            PlayerRepository playerRepository,
            HandicapService handicapService) {
        this.repository = repository;
        this.playerRepository = playerRepository;
        this.handicapService = handicapService;
    }

    @GetMapping
    public List<Round> all() {
        return repository.findAll();
    }

    @PostMapping
    public Round newRound(@RequestBody Round newRound) {
        // Link bidirectional child references for the JPA cascaded save
        if (newRound.getScores() != null) {
            for (HoleScore score : newRound.getScores()) {
                score.setRound(newRound);
            }
        }

        // Save round and nested scores atomically
        Round savedRound = repository.save(newRound);

        // Fetch all rounds played by this golfer to recalculate their index
        Player player = savedRound.getPlayer();
        if (player != null) {
            List<Round> playerRounds = repository.findByPlayerId(player.getId());
            Double newIndex = handicapService.calculateHandicapIndex(playerRounds);
            if (newIndex != null) {
                player.setHandicapIndex(newIndex);
                playerRepository.save(player);
                // Sync model reference for the response JSON
                savedRound.setPlayer(player);
            }
        }

        return savedRound;
    }

    @DeleteMapping("/{id}")
    public void deleteRound(@PathVariable Long id) {
        repository.deleteById(id);
    }
}
