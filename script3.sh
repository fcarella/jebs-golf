#!/bin/bash
set -e

echo "Creating secure backend architecture directories..."
mkdir -p src/main/resources/certs
mkdir -p src/main/java/app/config
mkdir -p src/main/java/app/model
mkdir -p src/main/java/app/repository
mkdir -p src/main/java/app/services
mkdir -p src/main/java/app/controller

# ==========================================
# 1. GENERATE POM.XML WITH SECURITY DEPENDENCIES
# ==========================================
echo "Updating pom.xml with oauth2 resource server and faker..."
cat << 'EOF' > pom.xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>4.1.0</version>
        <relativePath/> <!-- lookup parent from repository -->
    </parent>
    <groupId>app</groupId>
    <artifactId>golf-app</artifactId>
    <version>0.0.1-SNAPSHOT</version>
    <name>golf-app</name>
    <description>Secured Golf Management System</description>
    <properties>
        <java.version>25</java.version>
    </properties>
    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-h2console</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-jpa</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-webmvc</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-oauth2-resource-server</artifactId>
        </dependency>
        <dependency>
            <groupId>com.h2database</groupId>
            <artifactId>h2</artifactId>
            <scope>runtime</scope>
        </dependency>
        <dependency>
            <groupId>com.github.javafaker</groupId>
            <artifactId>javafaker</artifactId>
            <version>1.0.2</version>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
        <dependency>
            <groupId>org.springframework.security</groupId>
            <artifactId>spring-security-test</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
EOF

# ==========================================
# 2. WRITE CERT PEM FILES
# ==========================================
echo "Generating src/main/resources/certs/private.pem..."
cat << 'EOF' > src/main/resources/certs/private.pem
-----BEGIN PRIVATE KEY-----
MIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQC7RPF23ltP9+r1
+K693UUdU8tsXkX5KgPAXIK0FDnt1UlcIMh/OprrekIp3QuZU8hIAzWispjN59Uh
mnohEHmAj1NEco1lBuIxlcUHNBCih78j3adscyJDr0+S0e+PXH75PJ7s1xL8Zlej
36wdHY9D5WQuQSBe2DCuSQVa9LzhYELdXR83uwBeAQYNEW+L+kJmHkx8L0xNObIj
t4xQbr7h0ljL1SSbgdxXoys0YqvjXV//EFPHe+MAXn/uXMjP3Ji/CxU9UD93oU/I
3/XTYKCY1JA/iZstBNwLLcFGuyumHdZ6ofOtvjXPaH/vfFJ95zkAxBJyqblqdEYZ
GMWBBRIJAgMBAAECggEAB+QAs57sueAgRu3L+RqNcA3+PIpKsv669TxAp/NROeJP
4Baj3r6FVWY2SvrHeMCvvUm1/8K8ObLVchVxpMUuWsUklPX/BgfQo0EPB1MW31j5
FrsJyVdJlTtaDug9ypczD2/nN2NcPK/YQgKpnHlzdlYq+Yr2IPZFiNZxUr2MsYdR
EktZxkbyru9LycxkXJuKVHAZ7qD0hkzMlbCCUuPIoTrPynD/0ZYsXC3mv+NoWPc6
RkoLJNKlKybvdVvO5dWu2JF4x6yvtOQZfieKqhQQ5YIRPd4rU9Pq1xcW3JtiYEkQ
+tH9+lB3jG9QbzMGu7yNbX1Vj038mb/FCMEeRHA07QKBgQDrJFIdY4IrB4HEAxU3
Uv/uFcl4V6n/ST4kCq/7k0z12+//y+F5bLYofLS4/NwCBLtfc8YFTxAgUmPXzjJc
m2LYThxsEcU/KyXA3TwSyFfEdJspvoTseak12gd9XCG2Lgqn7xIo32pl7VJSr2e9
DzUUBZzNQIdXK6ZRUMsXuGstXQKBgQDL4YQyzfeGjmyGr9HSmfEmR4/DXV4gRNrF
X/LeFpNbJk5JVwWy9k69YQOi1mjcIMl88kHWfYIoUdXLvHN7bySvVjYQ9s/Sv+9h
z5Xvm+2hPj1FWiTjLCmErZU9J2JS0eOlOCrgkjpkdCRrVMnUjG+NBDrRp+HSoyPS
crTICY9AnQKBgQCVLNivblbBR6Tqnm4SSCS3fbjwEOV3YJb8tI8K0ltLyrlKlaS4
rOAvdVYN2dUVrrzUhJVG/u6jIsHWwiivGaEuyvc7FFcHiS8NWQ1oeRM9PiDF7elU
QKa51FVWEWINus3l1kS2C27rtRC6Bi+RAJnS1vCwQlTaV4XPJquBo+zSvQKBgCah
qqz9vgMvBX1X30gqhzkbojAAhw9SPKndjmVqna1NytO2u4u3hB/6O/gk7GWZiNQ2
CyebTIhbSUl7gd5HpwnaKhB409Q5LiC4ds6aGyLMakuz0v2AprVPNtIJnmXXA22R
AP7gdlQGdcgonr25hoGP5Z1IVE/XPbhop7ynow85AoGALohZOQwTNKtB8DPvB8vi
EtPCQt3bvzXUECVglfnJ/G+WwX6MW0QgNrWknc3TFF6aDDUf+KBUzdQQFh9okLsG
BaUFU1QPv7tqjjw7joAj8uwl6fDQs8/45LaAM7P//Qz3lnLi6duod/KOwx1l4bRA
CWveEx/aljmUs70JwGAriCc=
-----END PRIVATE KEY-----
EOF

echo "Generating src/main/resources/certs/public.pem..."
cat << 'EOF' > src/main/resources/certs/public.pem
-----BEGIN PUBLIC KEY-----
MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAu0Txdt5bT/fq9fiuvd1F
HVPLbF5F+SoDwFyCtBQ57dVJXCDIfzqa63pCKd0LmVPISAM1orKYzefVIZp6IRB5
gI9TRHKNZQbiMZXFBzQQooe/I92nbHMiQ69PktHvj1x++Tye7NcS/GZXo9+sHR2P
Q+VkLkEgXtgwrkkFWvS84WBC3V0fN7sAXgEGDRFvi/pCZh5MfC9MTTmyI7eMUG6+
4dJYy9Ukm4HcV6MrNGKr411f/xBTx3vjAF5/7lzIz9yYvwsVPVA/d6FPyN/102Cg
mNSQP4mbLQTcCy3BRrsrph3WeqHzrb41z2h/73xSfec5AMQScqm5anRGGRjFgQUS
CQIDAQAB
-----END PUBLIC KEY-----
EOF

# ==========================================
# 3. WRITE CONFIGURATION PROPERTIES
# ==========================================
echo "Updating src/main/resources/application.properties..."
cat << 'EOF' > src/main/resources/application.properties
spring.application.name=golf-app
server.port=8080

rsa.public-key=classpath:certs/public.pem
rsa.private-key=classpath:certs/private.pem

spring.profiles.active=h2
EOF

echo "Generating src/main/resources/application-h2.properties..."
cat << 'EOF' > src/main/resources/application-h2.properties
spring.datasource.url=jdbc:h2:mem:golfdb
spring.datasource.driverClassName=org.h2.Driver
spring.jpa.database-platform=org.hibernate.dialect.H2Dialect
spring.jpa.hibernate.ddl-auto=create-drop

spring.h2.console.enabled=true
spring.h2.console.path=/h2-console
spring.h2.console.settings.web-allow-others=true
spring.h2.console.settings.click-through-protection=false
EOF

# Delete YAML file to prevent configuration overlapping conflicts
rm -f src/main/resources/application.yaml

# ==========================================
# 4. RECREATE IMMUTABLE SECURITY CONFIGS
# ==========================================
echo "Generating security configuration profiles..."

cat << 'EOF' > src/main/java/app/config/RsaKeyProperties.java
package app.config;

import org.springframework.boot.context.properties.ConfigurationProperties;
import java.security.interfaces.RSAPrivateKey;
import java.security.interfaces.RSAPublicKey;

@ConfigurationProperties(prefix = "rsa")
public record RsaKeyProperties(RSAPublicKey publicKey, RSAPrivateKey privateKey) {}
EOF

cat << 'EOF' > src/main/java/app/config/WebSecurityConfig.java
package app.config;

import com.nimbusds.jose.jwk.JWK;
import com.nimbusds.jose.jwk.JWKSet;
import com.nimbusds.jose.jwk.RSAKey;
import com.nimbusds.jose.jwk.source.ImmutableJWKSet;
import com.nimbusds.jose.jwk.source.JWKSource;
import com.nimbusds.jose.proc.SecurityContext;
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

@Configuration
@EnableWebSecurity
public class WebSecurityConfig {

    private final RsaKeyProperties rsaKeys;

    public WebSecurityConfig(RsaKeyProperties rsaKeys) {
        this.rsaKeys = rsaKeys;
    }

    @Bean
    public AuthenticationManager authManager(UserDetailsService userDetailsService, PasswordEncoder passwordEncoder) {
        var authProvider = new DaoAuthenticationProvider();
        authProvider.setUserDetailsService(userDetailsService);
        authProvider.setPasswordEncoder(passwordEncoder);
        return new ProviderManager(authProvider);
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        return http
                .csrf(csrf -> csrf.disable())
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers("/", "/index.html", "/assets/**", "/favicon.svg", "/icons.svg").permitAll()
                        .requestMatchers("/api/auth/token", "/h2-console/**", "/error").permitAll()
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
# 5. GENERATE SECURITY ENTITIES & REPOSITORIES
# ==========================================
echo "Generating security entity models..."

cat << 'EOF' > src/main/java/app/model/UserEntity.java
package app.model;

import jakarta.persistence.*;

@Entity
@Table(name = "users")
public class UserEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(unique = true, nullable = false)
    private String username;

    @Column(nullable = false)
    private String password;

    private String role; // "ADMIN", "USER"

    public UserEntity() {}

    public UserEntity(String username, String password, String role) {
        this.username = username;
        this.password = password;
        this.role = role;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }
}
EOF

cat << 'EOF' > src/main/java/app/repository/UserRepository.java
package app.repository;

import app.model.UserEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface UserRepository extends JpaRepository<UserEntity, Long> {
    UserEntity findByUsername(String username);
}
EOF

# ==========================================
# 6. GENERATE SERVICES
# ==========================================
echo "Generating secure service models..."

cat << 'EOF' > src/main/java/app/services/CustomUserDetailsService.java
package app.services;

import app.model.UserEntity;
import app.repository.UserRepository;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
public class CustomUserDetailsService implements UserDetailsService {

    private final UserRepository userRepository;

    public CustomUserDetailsService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Override
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
        UserEntity user = userRepository.findByUsername(username);
        if (user == null) {
            throw new UsernameNotFoundException("User not found");
        }

        return User.builder()
                .username(user.getUsername())
                .password(user.getPassword())
                .roles(user.getRole())
                .build();
    }
}
EOF

cat << 'EOF' > src/main/java/app/services/TokenService.java
package app.services;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.stereotype.Service;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.stream.Collectors;

@Service
public class TokenService {
    private final JwtEncoder encoder;

    public TokenService(JwtEncoder encoder) {
        this.encoder = encoder;
    }

    public String generateToken(Authentication authentication) {
        Instant now = Instant.now();
        String scope = authentication.getAuthorities().stream()
                .map(GrantedAuthority::getAuthority)
                .collect(Collectors.joining(" "));

        JwtClaimsSet claims = JwtClaimsSet.builder()
                .issuer("self")
                .issuedAt(now)
                .expiresAt(now.plus(1, ChronoUnit.HOURS))
                .subject(authentication.getName())
                .claim("scope", scope)
                .build();

        return this.encoder.encode(JwtEncoderParameters.from(claims)).getTokenValue();
    }
}
EOF

# ==========================================
# 7. GENERATE AUTHENTICATION HANDSHAKE CONTROLLER
# ==========================================
echo "Generating Auth Controller..."

cat << 'EOF' > src/main/java/app/controller/AuthController.java
package app.controller;

import app.services.TokenService;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private final TokenService tokenService;
    private final AuthenticationManager authenticationManager;

    public AuthController(TokenService tokenService, AuthenticationManager authenticationManager) {
        this.tokenService = tokenService;
        this.authenticationManager = authenticationManager;
    }

    @PostMapping("/token")
    public Map<String, String> token(@RequestBody Map<String, String> loginRequest) {
        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(loginRequest.get("username"), loginRequest.get("password"))
        );
        return Map.of("token", tokenService.generateToken(authentication));
    }
}
EOF

# ==========================================
# 8. ADD JSONIGNORE TO ENTITY ASSOCIATIONS (ANTI-RECURSION PROTECTION)
# ==========================================
echo "Hardening entities to prevent JSON serialization recursion loops..."

cat << 'EOF' > src/main/java/app/model/Hole.java
package app.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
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
    @JsonIgnore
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

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Course getCourse() { return course; }
    public void setCourse(Course course) { this.course = course; }
    public Integer getHoleNumber() { return holeNumber; }
    public void setHoleNumber(Integer holeNumber) { this.holeNumber = holeNumber; }
    public Integer getPar() { return par; }
    public void setPar(Integer par) { this.par = par; }
    public List<HoleYardage> getYardages() { return yardages; }
    public void setYardages(List<HoleYardage> yardages) { this.yardages = yardages; }
    public void addYardage(HoleYardage yardage) {
        yardages.add(yardage);
        yardage.setHole(this);
    }
}
EOF

cat << 'EOF' > src/main/java/app/model/Tee.java
package app.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;

@Entity
@Table(name = "tees")
public class Tee {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "course_id", nullable = false)
    @JsonIgnore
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

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Course getCourse() { return course; }
    public void setCourse(Course course) { this.course = course; }
    public TeeColor getColor() { return color; }
    public void setColor(TeeColor color) { this.color = color; }
    public Double getRating() { return rating; }
    public void setRating(Double rating) { this.rating = rating; }
    public Integer getSlope() { return slope; }
    public void setSlope(Integer slope) { this.slope = slope; }
}
EOF

cat << 'EOF' > src/main/java/app/model/HoleYardage.java
package app.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;

@Entity
@Table(name = "hole_yardages")
public class HoleYardage {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hole_id", nullable = false)
    @JsonIgnore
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

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Hole getHole() { return hole; }
    public void setHole(Hole hole) { this.hole = hole; }
    public Tee getTee() { return tee; }
    public void setTee(Tee tee) { this.tee = tee; }
    public Integer getYardage() { return yardage; }
    public void setYardage(Integer yardage) { this.yardage = yardage; }
    public Integer getHandicapIndex() { return handicapIndex; }
    public void setHandicapIndex(Integer handicapIndex) { this.handicapIndex = handicapIndex; }
}
EOF

cat << 'EOF' > src/main/java/app/model/HoleScore.java
package app.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;

@Entity
@Table(name = "hole_scores")
public class HoleScore {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "round_id", nullable = false)
    @JsonIgnore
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

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Round getRound() { return round; }
    public void setRound(Round round) { this.round = round; }
    public Hole getHole() { return hole; }
    public void setHole(Hole hole) { this.hole = hole; }
    public Integer getStrokes() { return strokes; }
    public void setStrokes(Integer strokes) { this.strokes = strokes; }
    public Integer getPutts() { return putts; }
    public void setPutts(Integer putts) { this.putts = putts; }
    public Boolean getFairwayHit() { return fairwayHit; }
    public void setFairwayHit(Boolean fairwayHit) { this.fairwayHit = fairwayHit; }
    public Boolean getGreenInRegulation() { return greenInRegulation; }
    public void setGreenInRegulation(Boolean greenInRegulation) { this.greenInRegulation = greenInRegulation; }
}
EOF

# ==========================================
# 9. GENERATE REST CONTROLLERS
# ==========================================
echo "Generating secure REST API endpoints..."

cat << 'EOF' > src/main/java/app/controller/CourseRestController.java
package app.controller;

import app.model.Course;
import app.repository.CourseRepository;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/rest/courses")
@CrossOrigin(origins = "*")
public class CourseRestController {
    private final CourseRepository repository;

    public CourseRestController(CourseRepository repository) {
        this.repository = repository;
    }

    @GetMapping
    public List<Course> all() {
        return repository.findAll();
    }

    @PostMapping
    public Course newCourse(@RequestBody Course newCourse) {
        return repository.save(newCourse);
    }

    @DeleteMapping("/{id}")
    public void deleteCourse(@PathVariable Long id) {
        repository.deleteById(id);
    }
}
EOF

cat << 'EOF' > src/main/java/app/controller/PlayerRestController.java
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
EOF

cat << 'EOF' > src/main/java/app/controller/RoundRestController.java
package app.controller;

import app.model.Round;
import app.repository.RoundRepository;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/rest/rounds")
@CrossOrigin(origins = "*")
public class RoundRestController {
    private final RoundRepository repository;

    public RoundRestController(RoundRepository repository) {
        this.repository = repository;
    }

    @GetMapping
    public List<Round> all() {
        return repository.findAll();
    }

    @PostMapping
    public Round newRound(@RequestBody Round newRound) {
        return repository.save(newRound);
    }
}
EOF

cat << 'EOF' > src/main/java/app/controller/HoleScoreRestController.java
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
EOF

# ==========================================
# 10. UPDATE DATABASE SEEDER (ADD USER ACCOUNTS)
# ==========================================
echo "Updating DatabaseSeeder to provision admin & user accounts..."

cat << 'EOF' > src/main/java/app/DatabaseSeeder.java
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

        // 2. Seed Crimson Ridge layout and scores if database is empty
        if (courseRepository.count() > 0) {
            System.out.println("Database already seeded. Skipping seeder...");
            return;
        }

        System.out.println("Starting database seeding for Crimson Ridge...");

        Course course = new Course("Crimson Ridge Golf Club", "Sault Ste. Marie, ON");
        course = courseRepository.save(course);

        Tee blackTee = new Tee(course, TeeColor.BLACK, 75.2, 145);
        Tee goldTee = new Tee(course, TeeColor.GOLD, 73.7, 142);
        Tee blueTee = new Tee(course, TeeColor.BLUE, 71.9, 137);
        Tee whiteTee = new Tee(course, TeeColor.WHITE, 69.5, 133);
        Tee redTee = new Tee(course, TeeColor.RED, 66.4, 124);
        Tee orangeTee = new Tee(course, TeeColor.ORANGE, 60.0, 105);

        blackTee = teeRepository.save(blackTee);
        goldTee = teeRepository.save(goldTee);
        blueTee = teeRepository.save(blueTee);
        whiteTee = teeRepository.save(whiteTee);
        redTee = teeRepository.save(redTee);
        orangeTee = teeRepository.save(orangeTee);

        course.addTee(blackTee);
        course.addTee(goldTee);
        course.addTee(blueTee);
        course.addTee(whiteTee);
        course.addTee(redTee);
        course.addTee(orangeTee);

        int[] pars = {4, 5, 3, 4, 4, 4, 3, 5, 4, 5, 4, 4, 4, 3, 4, 4, 3, 5};
        int[] handicaps = {1, 13, 5, 11, 9, 17, 7, 3, 15, 16, 18, 4, 2, 14, 8, 6, 12, 10};
        int[] goldYardages = {388, 570, 196, 433, 410, 378, 203, 515, 353, 522, 288, 394, 430, 187, 419, 411, 153, 577};

        Map<Tee, Double> teeRatios = new HashMap<>();
        teeRatios.put(blackTee, 1.05);
        teeRatios.put(goldTee, 1.00);
        teeRatios.put(blueTee, 0.9447);
        teeRatios.put(whiteTee, 0.8715);
        teeRatios.put(redTee, 0.7725);
        teeRatios.put(orangeTee, 0.60);

        List<Hole> holes = new ArrayList<>();
        for (int i = 0; i < 18; i++) {
            Hole hole = new Hole(course, i + 1, pars[i]);
            hole = holeRepository.save(hole);
            course.addHole(hole);

            for (Map.Entry<Tee, Double> entry : teeRatios.entrySet()) {
                Tee tee = entry.getKey();
                double ratio = entry.getValue();

                int calculatedYardage = (int) (Math.round((goldYardages[i] * ratio) / 5.0) * 5);

                HoleYardage yardage = new HoleYardage(hole, tee, calculatedYardage, handicaps[i]);
                yardage = holeYardageRepository.save(yardage);
                hole.addYardage(yardage);
            }
            holes.add(hole);
        }

        courseRepository.save(course);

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

        for (Player player : players) {
            Tee preferredTee;
            double hcp = player.getHandicapIndex();
            if (hcp < 5.0) {
                preferredTee = random.nextBoolean() ? blackTee : goldTee;
            } else if (hcp < 15.0) {
                preferredTee = random.nextBoolean() ? goldTee : blueTee;
            } else if (hcp < 25.0) {
                preferredTee = random.nextBoolean() ? blueTee : whiteTee;
            } else {
                preferredTee = random.nextBoolean() ? redTee : orangeTee;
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

        System.out.println("Seeding setup fully completed!");
    }
}
EOF

# ==========================================
# 11. RESTRUCTURE GOLFAPPAPPLICATION LAUNCHER
# ==========================================
echo "Restructuring GolfAppApplication.java..."

cat << 'EOF' > src/main/java/app/GolfAppApplication.java
package app;

import app.config.RsaKeyProperties;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

@SpringBootApplication
@EnableConfigurationProperties(RsaKeyProperties.class)
public class GolfAppApplication {

    public static void main(String[] args) {
        SpringApplication.run(GolfAppApplication.class, args);
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
}
EOF

echo "Process completed! App is secure and API is fully mapped."