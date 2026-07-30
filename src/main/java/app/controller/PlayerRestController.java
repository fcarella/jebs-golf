package app.controller;

import app.model.Player;
import app.repository.PlayerRepository;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/rest/players")
@CrossOrigin(origins = "*")
public class PlayerRestController {
    private final PlayerRepository repository;

    public PlayerRestController(PlayerRepository repository) {
        this.repository = repository;
    }

    @GetMapping
    public List<Player> all() {
        return repository.findAll();
    }

    @PostMapping
    public Player newPlayer(@RequestBody Player newPlayer) {
        return repository.save(newPlayer);
    }
}
