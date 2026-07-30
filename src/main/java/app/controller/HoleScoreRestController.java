package app.controller;

import app.model.HoleScore;
import app.repository.HoleScoreRepository;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/rest/hole-scores")
@CrossOrigin(origins = "*")
public class HoleScoreRestController {
    private final HoleScoreRepository repository;

    public HoleScoreRestController(HoleScoreRepository repository) {
        this.repository = repository;
    }

    @PostMapping
    public HoleScore newHoleScore(@RequestBody HoleScore newHoleScore) {
        return repository.save(newHoleScore);
    }
}
