#!/bin/bash
set -e

echo "Creating Handicap Service..."

# ==========================================
# 1. GENERATE HANDICAP SERVICE (WHS ALGORITHM)
# ==========================================
cat << 'EOF' > src/main/java/app/services/HandicapService.java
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
EOF

# ==========================================
# 2. UPDATE ROUND REST CONTROLLER
# ==========================================
echo "Updating RoundRestController to trigger handicap recalculation..."
cat << 'EOF' > src/main/java/app/controller/RoundRestController.java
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
EOF

# ==========================================
# 3. UPDATE FRONTEND SCORECARD FORM (SINGLE PAYLOAD)
# ==========================================
echo "Updating RoundForm.jsx to submit scorecard as a unified transaction..."
cat << 'EOF' > frontend/src/RoundForm.jsx
import { useState, useEffect } from 'react';
import api from './api/axiosConfig';
import { formatTeeColor } from './CourseList';

function RoundForm({ players, courses, onAddRound }) {
  const [selectedPlayerId, setSelectedPlayerId] = useState('');
  const [selectedCourseId, setSelectedCourseId] = useState('');
  const [selectedTeeId, setSelectedTeeId] = useState('');
  const [date, setDate] = useState(new Date().toISOString().split('T')[0]);

  const [availableTees, setAvailableTees] = useState([]);
  const [selectedCourse, setSelectedCourse] = useState(null);
  const [scorecardEntries, setScorecardEntries] = useState([]);

  useEffect(() => {
    if (selectedCourseId) {
      const course = courses.find(c => c.id === parseInt(selectedCourseId));
      if (course) {
        setSelectedCourse(course);
        setAvailableTees(course.tees || []);
        const initialEntries = (course.holes || []).map(h => ({
          holeId: h.id,
          holeNumber: h.holeNumber,
          par: h.par,
          strokes: h.par,
          putts: 2,
          fairwayHit: h.par > 3 ? true : null
        }));
        setScorecardEntries(initialEntries);
      }
    } else {
      setSelectedCourse(null);
      setAvailableTees([]);
      setScorecardEntries([]);
    }
  }, [selectedCourseId, courses]);

  const handleScoreChange = (index, field, value) => {
    const updated = [...scorecardEntries];
    updated[index][field] = value;
    setScorecardEntries(updated);
  };

  const calculateGIR = (strokes, putts, par) => {
    return (strokes - putts) <= (par - 2);
  };

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!selectedPlayerId || !selectedCourseId || !selectedTeeId) {
      alert("Please fill in player, course, and tee options.");
      return;
    }

    const player = players.find(p => p.id === parseInt(selectedPlayerId));
    const course = courses.find(c => c.id === parseInt(selectedCourseId));
    const tee = availableTees.find(t => t.id === parseInt(selectedTeeId));

    // Compile nested scorecard array
    const scoresPayload = scorecardEntries.map(entry => ({
      hole: { id: entry.holeId },
      strokes: parseInt(entry.strokes),
      putts: parseInt(entry.putts),
      fairwayHit: entry.fairwayHit,
      greenInRegulation: calculateGIR(entry.strokes, entry.putts, entry.par)
    }));

    // Unified transaction payload
    const roundData = {
      player,
      course,
      teePlayed: tee,
      date,
      scores: scoresPayload
    };

    api.post('/rest/rounds', roundData)
    .then(res => {
      onAddRound(res.data);
      alert("Official scorecard successfully logged! handicap index updated dynamically.");
      setSelectedPlayerId('');
      setSelectedCourseId('');
      setSelectedTeeId('');
    })
    .catch(err => alert("Error logging scorecard: " + err.message));
  };

  return (
    <div style={{ padding: '20px' }}>
      <h2>Submit New Scorecard</h2>
      <form onSubmit={handleSubmit} style={{ background: 'var(--social-bg)', padding: '20px', borderRadius: '8px', border: '1px solid var(--border)', marginBottom: '30px' }}>
        <div style={{ display: 'flex', gap: '15px', flexWrap: 'wrap', marginBottom: '20px' }}>

          <div style={{ display: 'flex', flexDirection: 'column', gap: '5px', flex: '1 1 200px' }}>
            <label style={{ fontSize: '0.85rem', fontWeight: 'bold' }}>Player:</label>
            <select value={selectedPlayerId} onChange={e => setSelectedPlayerId(e.target.value)} required>
              <option value="">Select Player...</option>
              {players.map(p => (
                <option key={p.id} value={p.id}>{p.firstName} {p.lastName} (hcp: {p.handicapIndex})</option>
              ))}
            </select>
          </div>

          <div style={{ display: 'flex', flexDirection: 'column', gap: '5px', flex: '1 1 200px' }}>
            <label style={{ fontSize: '0.85rem', fontWeight: 'bold' }}>Course:</label>
            <select value={selectedCourseId} onChange={e => setSelectedCourseId(e.target.value)} required>
              <option value="">Select Golf Course...</option>
              {courses.map(c => (
                <option key={c.id} value={c.id}>{c.name}</option>
              ))}
            </select>
          </div>

          {selectedCourse && (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '5px', flex: '1 1 150px' }}>
              <label style={{ fontSize: '0.85rem', fontWeight: 'bold' }}>Tee set Played:</label>
              <select value={selectedTeeId} onChange={e => setSelectedTeeId(e.target.value)} required>
                <option value="">Tee Box...</option>
                {availableTees.map(t => (
                  <option key={t.id} value={t.id}>{formatTeeColor(t.color)} (Slope: {t.slope})</option>
                ))}
              </select>
            </div>
          )}

          <div style={{ display: 'flex', flexDirection: 'column', gap: '5px', flex: '1 1 150px' }}>
            <label style={{ fontSize: '0.85rem', fontWeight: 'bold' }}>Date Played:</label>
            <input type="date" value={date} onChange={e => setDate(e.target.value)} required />
          </div>

        </div>

        {selectedCourse && scorecardEntries.length > 0 && (
          <div>
            <h3>Input Hole Scores</h3>
            <div className="table-responsive" style={{ marginBottom: '20px' }}>
              <table>
                <thead>
                  <tr>
                    <th>Hole</th>
                    <th>Par</th>
                    <th>Strokes</th>
                    <th>Putts</th>
                    <th>Fairway Hit</th>
                    <th>Predicted GIR</th>
                  </tr>
                </thead>
                <tbody>
                  {scorecardEntries.map((entry, index) => (
                    <tr key={entry.holeId}>
                      <td><strong>{entry.holeNumber}</strong></td>
                      <td>{entry.par}</td>
                      <td>
                        <input type="number" min="1" max="15" value={entry.strokes} onChange={e => handleScoreChange(index, 'strokes', e.target.value)} style={{ width: '60px' }} required />
                      </td>
                      <td>
                        <input type="number" min="0" max="6" value={entry.putts} onChange={e => handleScoreChange(index, 'putts', e.target.value)} style={{ width: '60px' }} required />
                      </td>
                      <td>
                        {entry.par > 3 ? (
                          <input type="checkbox" checked={entry.fairwayHit || false} onChange={e => handleScoreChange(index, 'fairwayHit', e.target.checked)} />
                        ) : (
                          <span style={{ color: '#9ca3af', fontSize: '0.85rem' }}>N/A</span>
                        )}
                      </td>
                      <td>
                        {calculateGIR(entry.strokes, entry.putts, entry.par) ? (
                          <span style={{ color: 'var(--accent)', fontWeight: 'bold' }}>Yes</span>
                        ) : (
                          <span style={{ color: '#9ca3af' }}>No</span>
                        )}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <button type="submit" style={{ width: '100%', padding: '12px' }}>Submit Scorecard to Database</button>
          </div>
        )}
      </form>
    </div>
  );
}

export default RoundForm;
EOF

# ==========================================
# 4. UPDATE APP.JSX REFETCH SYNCHRONIZATION
# ==========================================
echo "Updating App.jsx to synchronize dashboard with updated player handicaps..."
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
import { ProtectedRoute } from './routes/ProtectedRoute';

import './App.css';

function App() {
  const { token, setToken, isAdmin } = useAuth();

  const [courses, setCourses] = useState([]);
  const [players, setPlayers] = useState([]);
  const [rounds, setRounds] = useState([]);

  const [username, setUsername] = useState('admin');
  const [password, setPassword] = useState('admin');
  const [loading, setLoading] = useState(true);

  // 1. HANDSHAKE
  const handleLogin = async (e) => {
    e.preventDefault();
    try {
      const response = await fetch('/api/auth/token', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ username, password })
      });
      if (response.ok) {
        const data = await response.json();
        setToken(data.token);
      } else {
        alert("Login Handshake Failed.");
      }
    } catch (err) {
      console.error("Login Connection Error:", err);
    }
  };

  // 2. READ DATA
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

  // 3. MUTATOR HELPERS (Lifting State Up)
  const handleAddCourse = (newCourse) => setCourses([...courses, newCourse]);
  const handleAddPlayer = (newPlayer) => setPlayers([...players, newPlayer]);

  const handleAddRound = (newRound) => {
    setRounds([...rounds, newRound]);
    // REFETCH players state to synchronize updated handicap indices instantly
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
    return (
      <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', height: '80vh' }}>
        <div className="login-container" style={{ background: 'var(--social-bg)', padding: '35px', borderRadius: '12px', border: '1px solid var(--border)', boxShadow: 'var(--shadow)', width: '100%', maxWidth: '400px' }}>
          <h1 style={{ textAlign: 'center', color: 'var(--accent)' }}>⛳ Golf Club Login</h1>
          <p style={{ textAlign: 'center', fontSize: '0.9rem', marginBottom: '25px' }}>Verify Identity using RSA Secured Keys</p>
          <form onSubmit={handleLogin} style={{ display: 'flex', flexDirection: 'column', gap: '15px' }}>
            <input type="text" value={username} onChange={(e) => setUsername(e.target.value)} placeholder="Username" required />
            <input type="password" value={password} onChange={(e) => setPassword(e.target.value)} placeholder="Password" required />
            <button type="submit" style={{ padding: '12px' }}>Request JWT Token</button>
          </form>
        </div>
      </div>
    );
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

echo "Scorecard dynamic handicapping upgrade setup completed successfully."