package app.repository;

import app.model.Tee;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface TeeRepository extends JpaRepository<Tee, Long> {
    List<Tee> findByCourseId(Long courseId);
}
