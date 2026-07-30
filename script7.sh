#!/bin/bash
set -e

echo "Updating AuthController to support registration..."

# ==========================================
# 1. UPDATE AUTHCONTROLLER WITH REGISTER ENDPOINT
# ==========================================
cat << 'EOF' > src/main/java/app/controller/AuthController.java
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
EOF

# ==========================================
# 2. UPDATE SECURITY CONFIG TO PERMIT REGISTRATION
# ==========================================
echo "Updating WebSecurityConfig.java to permit /api/auth/register..."
cat << 'EOF' > src/main/java/app/config/WebSecurityConfig.java
package app.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.ProviderManager;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationConverter;
import org.springframework.security.oauth2.server.resource.authentication.JwtGrantedAuthoritiesConverter;
import org.springframework.security.web.SecurityFilterChain;
import com.nimbusds.jose.jwk.JWK;
import com.nimbusds.jose.jwk.JWKSet;
import com.nimbusds.jose.jwk.RSAKey;
import com.nimbusds.jose.jwk.source.ImmutableJWKSet;
import com.nimbusds.jose.jwk.source.JWKSource;
import com.nimbusds.jose.proc.SecurityContext;

@Configuration
@EnableWebSecurity
public class WebSecurityConfig {

    private final RsaKeyProperties rsaKeys;

    public WebSecurityConfig(RsaKeyProperties rsaKeys) {
        this.rsaKeys = rsaKeys;
    }

    @Bean
    public AuthenticationManager authManager(UserDetailsService userDetailsService, PasswordEncoder passwordEncoder) {
        var authProvider = new DaoAuthenticationProvider(userDetailsService);
        authProvider.setPasswordEncoder(passwordEncoder);
        return new ProviderManager(authProvider);
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        return http
                .csrf(csrf -> csrf.disable())
                .authorizeHttpRequests(auth -> auth
                        // 1. PERMIT React static files
                        .requestMatchers("/", "/index.html", "/assets/**", "/favicon.svg", "/icons.svg").permitAll()

                        // 2. PERMIT Swagger UI & OpenAPI Specification Definitions
                        .requestMatchers(
                                "/swagger-ui/**",
                                "/v3/api-docs/**",
                                "/swagger-ui.html"
                        ).permitAll()

                        // 3. PERMIT Handshake endpoints and H2 Console
                        .requestMatchers("/api/auth/token", "/api/auth/register", "/h2-console/**", "/error").permitAll()

                        // 4. SECURE REST endpoints
                        .requestMatchers("/api/rest/**").hasAnyRole("ADMIN", "USER")
                        .anyRequest().authenticated()
                )
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .oauth2ResourceServer(oauth2 -> oauth2.jwt(jwt ->
                        jwt.jwtAuthenticationConverter(jwtAuthenticationConverter())))
                .headers(headers -> headers.frameOptions(frame -> frame.disable()))
                .build();
    }

    @Bean
    public JwtAuthenticationConverter jwtAuthenticationConverter() {
        JwtGrantedAuthoritiesConverter grantedAuthoritiesConverter = new JwtGrantedAuthoritiesConverter();
        grantedAuthoritiesConverter.setAuthorityPrefix("");
        grantedAuthoritiesConverter.setAuthoritiesClaimName("scope");

        JwtAuthenticationConverter jwtAuthenticationConverter = new JwtAuthenticationConverter();
        jwtAuthenticationConverter.setJwtGrantedAuthoritiesConverter(grantedAuthoritiesConverter);
        return jwtAuthenticationConverter;
    }

    @Bean
    JwtDecoder jwtDecoder() {
        return NimbusJwtDecoder.withPublicKey(rsaKeys.publicKey()).build();
    }

    @Bean
    JwtEncoder jwtEncoder() {
        JWK jwk = new RSAKey.Builder(rsaKeys.publicKey()).privateKey(rsaKeys.privateKey()).build();
        JWKSource<SecurityContext> jwks = new ImmutableJWKSet<>(new JWKSet(jwk));
        return new NimbusJwtEncoder(jwks);
    }
}
EOF

# ==========================================
# 3. GENERATE FRONTEND LOGIN/SIGNUP COMPONENT (Login.jsx)
# ==========================================
echo "Generating frontend/src/Login.jsx..."
cat << 'EOF' > frontend/src/Login.jsx
import { useState } from 'react';

function Login({ onLoginSuccess }) {
  const [isRegistering, setIsRegistering] = useState(false);
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');

  const handleSubmit = async (e) => {
    e.preventDefault();

    if (isRegistering) {
      if (password !== confirmPassword) {
        alert("Passwords do not match!");
        return;
      }

      try {
        const response = await fetch('/api/auth/register', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ username, password })
        });
        const data = await response.json();

        if (data.error) {
          alert(data.error);
        } else {
          alert("Registration successful! You can now log in.");
          setIsRegistering(false);
          setPassword('');
          setConfirmPassword('');
        }
      } catch (err) {
        console.error("Registration connection error:", err);
      }
    } else {
      try {
        const response = await fetch('/api/auth/token', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ username, password })
        });

        if (response.ok) {
          const data = await response.json();
          onLoginSuccess(data.token);
        } else {
          alert("Login failed. Check your credentials.");
        }
      } catch (err) {
        console.error("Login Connection Error:", err);
      }
    }
  };

  return (
    <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', height: '80vh' }}>
      <div className="login-container" style={{ background: 'var(--social-bg)', padding: '35px', borderRadius: '12px', border: '1px solid var(--border)', boxShadow: 'var(--shadow)', width: '100%', maxWidth: '400px' }}>
        <h1 style={{ textAlign: 'center', color: 'var(--accent)', margin: '0 0 10px 0' }}>
          {isRegistering ? '⛳ my.Golf Sign Up' : '⛳ my.Golf Login'}
        </h1>
        <p style={{ textAlign: 'center', fontSize: '0.9rem', marginBottom: '25px' }}>
          {isRegistering ? 'Create your unique golf club account' : 'Verify identity using RSA secured keys'}
        </p>

        <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', gap: '15px' }}>
          <input
            type="text"
            value={username}
            onChange={(e) => setUsername(e.target.value)}
            placeholder="Username"
            required
          />
          <input
            type="password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            placeholder="Password"
            required
          />

          {isRegistering && (
            <input
              type="password"
              value={confirmPassword}
              onChange={(e) => setConfirmPassword(e.target.value)}
              placeholder="Confirm Password"
              required
            />
          )}

          <button type="submit" style={{ padding: '12px' }}>
            {isRegistering ? 'Register Account' : 'Request JWT Token'}
          </button>
        </form>

        <p style={{ textAlign: 'center', marginTop: '20px', fontSize: '0.9rem', margin: '20px 0 0' }}>
          {isRegistering ? 'Already have an account?' : "Don't have an account yet?"}{' '}
          <button
            type="button"
            onClick={() => {
              setIsRegistering(!isRegistering);
              setPassword('');
              setConfirmPassword('');
            }}
            style={{ background: 'none', border: 'none', color: 'var(--accent)', cursor: 'pointer', padding: 0, textDecoration: 'underline', font: 'inherit', fontWeight: 'bold' }}
          >
            {isRegistering ? 'Log In' : 'Sign Up'}
          </button>
        </p>
      </div>
    </div>
  );
}

export default Login;
EOF

# ==========================================
# 4. REFACTOR APP.JSX TO RENDER CLEAN LOGIN
# ==========================================
echo "Refactoring App.jsx to load Login component..."
cat << 'EOF' > frontend/src/App.jsx
import { useState, useEffect } from 'react';
import { Routes, Route } from 'react-router';
import { useAuth } from './provider/AuthProvider';
import api from './api/axiosConfig';

import Navbar from './Navbar';
import Home from './Home';
import CourseList from './CourseList';
import PlayerList from './PlayerList';
import RoundForm from './RoundForm';
import Login from './Login';
import { ProtectedRoute } from './routes/ProtectedRoute';

import './App.css';

function App() {
  const { token, setToken } = useAuth();

  const [courses, setCourses] = useState([]);
  const [players, setPlayers] = useState([]);
  const [rounds, setRounds] = useState([]);

  const [username, setUsername] = useState('admin');
  const [loading, setLoading] = useState(true);

  // READ DATA (Authenticated via global axios interceptor)
  useEffect(() => {
    if (!token) {
      setLoading(false);
      return;
    }
    setLoading(true);

    Promise.all([
      api.get('/rest/courses').then(res => res.data),
      api.get('/rest/players').then(res => res.data),
      api.get('/rest/rounds').then(res => res.data)
    ])
    .then(([coursesData, playersData, roundsData]) => {
      setCourses(coursesData);
      setPlayers(playersData);
      setRounds(roundsData);
      setLoading(false);
    })
    .catch(err => {
      console.error("Authenticated Fetch Failure:", err);
      setLoading(false);
    });
  }, [token]);

  // MUTATOR HELPERS (Lifting State Up)
  const handleAddCourse = (newCourse) => setCourses([...courses, newCourse]);
  const handleAddPlayer = (newPlayer) => setPlayers([...players, newPlayer]);

  const handleAddRound = (newRound) => {
    setRounds([...rounds, newRound]);
    api.get('/rest/players')
      .then(res => setPlayers(res.data))
      .catch(err => console.error("Error synchronizing handicap state:", err));
  };

  const handleDeleteCourse = (id) => {
    if (!window.confirm("Are you sure you want to delete this course layout? This will clear its configuration.")) return;

    api.delete(`/rest/courses/${id}`)
      .then(() => {
        setCourses(courses.filter(c => c.id !== id));
      })
      .catch(err => alert("Unauthorized: Only Admins can delete course layouts."));
  };

  // --- RENDER LOGIC ---

  if (loading) return <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', height: '100vh' }}><h2>Connecting to S26 Golf Database Engine...</h2></div>;

  if (!token) {
    return <Login onLoginSuccess={(t) => setToken(t)} />;
  }

  return (
    <div className="app-container">
      <Navbar username={username} />
      <Routes>
        <Route path="/" element={<Home courses={courses} players={players} rounds={rounds} />} />

        <Route element={<ProtectedRoute />}>
          <Route path="/courses" element={<CourseList courses={courses} onAddCourse={handleAddCourse} onDeleteCourse={handleDeleteCourse} />} />
          <Route path="/players" element={<PlayerList players={players} onAddPlayer={handleAddPlayer} />} />
          <Route path="/rounds" element={<RoundForm players={players} courses={courses} onAddRound={handleAddRound} />} />
        </Route>
      </Routes>
    </div>
  );
}

export default App;
EOF

echo "Registration setup successfully implemented!"


##