package app.controller;

import app.services.TokenService;
import app.model.UserEntity;
import app.repository.UserRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin(origins = "*")
public class AuthController {
    private final TokenService tokenService;
    private final AuthenticationManager authenticationManager;
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    public AuthController(
            TokenService tokenService,
            AuthenticationManager authenticationManager,
            UserRepository userRepository,
            PasswordEncoder passwordEncoder) {
        this.tokenService = tokenService;
        this.authenticationManager = authenticationManager;
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @PostMapping("/token")
    public Map<String, String> token(@RequestBody Map<String, String> loginRequest) {
        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(loginRequest.get("username"), loginRequest.get("password"))
        );
        return Map.of("token", tokenService.generateToken(authentication));
    }

    @PostMapping("/register")
    public Map<String, String> register(@RequestBody Map<String, String> registerRequest) {
        String username = registerRequest.get("username");
        String password = registerRequest.get("password");

        if (username == null || username.isBlank() || password == null || password.isBlank()) {
            return Map.of("error", "Username and password cannot be empty");
        }

        if (password.length() < 4) {
            return Map.of("error", "Password must be at least 4 characters long");
        }

        if (userRepository.findByUsername(username) != null) {
            return Map.of("error", "Username is already taken");
        }

        UserEntity newUser = new UserEntity(username, passwordEncoder.encode(password), "USER");
        userRepository.save(newUser);
        return Map.of("message", "Registration successful");
    }
}
