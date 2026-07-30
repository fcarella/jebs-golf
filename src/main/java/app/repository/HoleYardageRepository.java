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
