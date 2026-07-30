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
