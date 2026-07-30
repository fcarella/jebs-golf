#!/bin/bash
# Exit immediately if a command exits with a non-zero status
set -e

echo "Installing react-router in frontend..."
cd frontend
npm install react-router
cd ..

echo "Creating frontend source directories..."
mkdir -p frontend/src/components

# ==========================================
# 1. GENERATE STYLES
# ==========================================

echo "Updating frontend/src/index.css (Golf Aesthetics Theme)..."
cat << 'EOF' > frontend/src/index.css
:root {
  --text: #1f2937;
  --text-h: #111827;
  --bg: #f9fafb;
  --border: #e5e7eb;
  --accent: #10b981;
  --accent-hover: #047857;
  --accent-bg: rgba(16, 185, 129, 0.1);
  --accent-border: rgba(16, 185, 129, 0.4);
  --social-bg: #ffffff;
  --shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -1px rgba(0, 0, 0, 0.06);

  --sans: system-ui, -apple-system, sans-serif;
  --mono: ui-monospace, monospace;

  font: 16px/1.5 var(--sans);
  color-scheme: light dark;
  color: var(--text);
  background: var(--bg);
  text-rendering: optimizeLegibility;
  -webkit-font-smoothing: antialiased;
}

@media (prefers-color-scheme: dark) {
  :root {
    --text: #e5e7eb;
    --text-h: #f9fafb;
    --bg: #111827;
    --border: #374151;
    --accent: #34d399;
    --accent-hover: #059669;
    --accent-bg: rgba(52, 211, 153, 0.15);
    --accent-border: rgba(52, 211, 153, 0.5);
    --social-bg: #1f2937;
  }
}

body {
  margin: 0;
  padding: 0;
}

#root {
  width: 100%;
  max-width: 1200px;
  margin: 0 auto;
  min-height: 100vh;
  box-sizing: border-box;
  padding: 20px;
}

h1, h2, h3 {
  color: var(--text-h);
  margin-top: 0;
}

input, select, button {
  font-family: inherit;
  font-size: 1rem;
  padding: 8px 12px;
  border-radius: 6px;
  border: 1px solid var(--border);
  background: var(--social-bg);
  color: var(--text);
  outline: none;
  transition: border-color 0.2s, box-shadow 0.2s;
}

input:focus, select:focus {
  border-color: var(--accent);
  box-shadow: 0 0 0 3px var(--accent-bg);
}

button {
  background-color: var(--accent);
  color: white;
  border: none;
  cursor: pointer;
  font-weight: 600;
}

button:hover {
  background-color: var(--accent-hover);
}

button:disabled {
  background-color: var(--border);
  cursor: not-allowed;
  color: #9ca3af;
}

.table-responsive {
  overflow-x: auto;
  margin-top: 15px;
  border-radius: 8px;
  border: 1px solid var(--border);
  background: var(--social-bg);
}

table {
  width: 100%;
  border-collapse: collapse;
  text-align: left;
}

th, td {
  padding: 12px 16px;
  border-bottom: 1px solid var(--border);
}

th {
  background-color: var(--bg);
  color: var(--text-h);
  font-weight: 600;
}

tr:last-child td {
  border-bottom: none;
}
EOF

# ==========================================
# 2. GENERATE REACT ENTRY POINT (main.jsx)
# ==========================================

echo "Generating frontend/src/main.jsx..."
cat << 'EOF' > frontend/src/main.jsx
import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { BrowserRouter } from 'react-router'
import './index.css'
import App from './App.jsx'

createRoot(document.getElementById('root')).render(
  <StrictMode>
    <BrowserRouter>
      <App />
    </BrowserRouter>
  </StrictMode>,
)
EOF

# ==========================================
# 3. GENERATE NAVIGATION BAR (Navbar.jsx)
# ==========================================

echo "Generating frontend/src/Navbar.jsx..."
cat << 'EOF' > frontend/src/Navbar.jsx
import { Link, useNavigate } from 'react-router';

function Navbar({ username, onLogout }) {
  const navigate = useNavigate();

  const handleSignOut = () => {
    onLogout();
    navigate("/");
  };

  return (
    <nav style={{
        padding: '1rem',
        backgroundColor: '#047857',
        color: 'white',
        marginBottom: '30px',
        display: 'flex',
        justifyContent: 'space-between',
        alignItems: 'center',
        borderRadius: '8px',
        boxShadow: '0 4px 6px -1px rgba(0, 0, 0, 0.1)'
    }}>
      <div style={{ display: 'flex', gap: '20px' }}>
        <Link to="/" style={{ color: 'white', textDecoration: 'none', fontWeight: 'bold' }}>🏠 Dashboard</Link>
        <Link to="/courses" style={{ color: 'white', textDecoration: 'none', fontWeight: 'bold' }}>⛳ Courses</Link>
        <Link to="/players" style={{ color: 'white', textDecoration: 'none', fontWeight: 'bold' }}>👥 Players</Link>
        <Link to="/rounds" style={{ color: 'white', textDecoration: 'none', fontWeight: 'bold' }}>📊 Scorecards</Link>
      </div>

      <div style={{ display: 'flex', alignItems: 'center', gap: '15px' }}>
        <span>👤 <strong>{username}</strong></span>
        <button onClick={handleSignOut} style={{ backgroundColor: '#dc2626', padding: '6px 12px' }}>
          Sign Out
        </button>
      </div>
    </nav>
  );
}

export default Navbar;
EOF

# ==========================================
# 4. GENERATE HOME PAGE (Home.jsx)
# ==========================================

echo "Generating frontend/src/Home.jsx..."
cat << 'EOF' > frontend/src/Home.jsx
import { Link } from 'react-router';

function Home({ courses, players, rounds }) {
  return (
    <div style={{ padding: '20px' }}>
      <div style={{ textAlign: 'center', padding: '40px 20px', background: 'var(--accent-bg)', borderRadius: '12px', border: '1px solid var(--accent-border)', marginBottom: '30px' }}>
        <h1>Fairway Metrics Club</h1>
        <p style={{ fontSize: '1.1rem' }}>Modern digital scorecard & golf performance management system.</p>
        <div style={{ fontSize: '70px', margin: '20px 0' }}>⛳🏌️‍♂️📊</div>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: '20px' }}>
        <div style={{ padding: '20px', background: 'var(--social-bg)', border: '1px solid var(--border)', borderRadius: '8px', boxShadow: 'var(--shadow)', textAlign: 'center' }}>
          <h3>Courses</h3>
          <p style={{ fontSize: '2.5rem', fontWeight: 'bold', margin: '10px 0', color: 'var(--accent)' }}>{courses.length}</p>
          <Link to="/courses"><button style={{ width: '100%' }}>View Layouts</button></Link>
        </div>

        <div style={{ padding: '20px', background: 'var(--social-bg)', border: '1px solid var(--border)', borderRadius: '8px', boxShadow: 'var(--shadow)', textAlign: 'center' }}>
          <h3>Players</h3>
          <p style={{ fontSize: '2.5rem', fontWeight: 'bold', margin: '10px 0', color: 'var(--accent)' }}>{players.length}</p>
          <Link to="/players"><button style={{ width: '100%' }}>Manage Handicaps</button></Link>
        </div>

        <div style={{ padding: '20px', background: 'var(--social-bg)', border: '1px solid var(--border)', borderRadius: '8px', boxShadow: 'var(--shadow)', textAlign: 'center' }}>
          <h3>Rounds Recorded</h3>
          <p style={{ fontSize: '2.5rem', fontWeight: 'bold', margin: '10px 0', color: 'var(--accent)' }}>{rounds.length}</p>
          <Link to="/rounds"><button style={{ width: '100%' }}>Log Scorecard</button></Link>
        </div>
      </div>
    </div>
  );
}

export default Home;
EOF

# ==========================================
# 5. GENERATE COURSE LIST & FORM (CourseList.jsx)
# ==========================================

echo "Generating frontend/src/CourseList.jsx..."
cat << 'EOF' > frontend/src/CourseList.jsx
import { useState } from 'react';

function CourseList({ token, courses, onAddCourse, onDeleteCourse }) {
  const [showAddForm, setShowAddForm] = useState(false);
  const [name, setName] = useState('');
  const [location, setLocation] = useState('');
  const [selectedCourse, setSelectedCourse] = useState(null);

  const handleSubmit = (e) => {
    e.preventDefault();
    const newCourse = { name, location };

    fetch('/api/rest/courses', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      },
      body: JSON.stringify(newCourse)
    })
    .then(res => {
      if (!res.ok) throw new Error("Course creation failed");
      return res.json();
    })
    .then(savedCourse => {
      onAddCourse(savedCourse);
      setName('');
      setLocation('');
      setShowAddForm(false);
      alert("New course added successfully!");
    })
    .catch(err => alert(err.message));
  };

  return (
    <div style={{ padding: '20px' }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '20px' }}>
        <h2>Golf Course Layouts</h2>
        <button onClick={() => setShowAddForm(!showAddForm)}>
          {showAddForm ? 'Cancel' : '➕ Add Course'}
        </button>
      </div>

      {showAddForm && (
        <form onSubmit={handleSubmit} style={{ background: 'var(--social-bg)', padding: '20px', borderRadius: '8px', border: '1px solid var(--border)', marginBottom: '30px' }}>
          <h3>Register New Golf Course</h3>
          <div style={{ display: 'flex', gap: '15px', flexWrap: 'wrap', marginBottom: '15px' }}>
            <input type="text" placeholder="Course Name" value={name} onChange={e => setName(e.target.value)} required style={{ flex: '1 1 250px' }} />
            <input type="text" placeholder="Location (City, Province)" value={location} onChange={e => setLocation(e.target.value)} required style={{ flex: '1 1 250px' }} />
          </div>
          <button type="submit">Save Course</button>
        </form>
      )}

      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(300px, 1fr))', gap: '20px' }}>
        {courses.map(course => (
          <div key={course.id} style={{ background: 'var(--social-bg)', border: '1px solid var(--border)', borderRadius: '8px', padding: '20px', boxShadow: 'var(--shadow)', position: 'relative' }}>
            <h3>{course.name}</h3>
            <p>📍 {course.location}</p>
            <p>🏌️‍♂️ <strong>Tees Available:</strong> {course.tees ? course.tees.map(t => t.color).join(', ') : 'None'}</p>

            <div style={{ display: 'flex', gap: '10px', marginTop: '15px' }}>
              <button onClick={() => setSelectedCourse(selectedCourse?.id === course.id ? null : course)} style={{ backgroundColor: 'transparent', color: 'var(--accent)', border: '1px solid var(--accent)', flex: '1' }}>
                {selectedCourse?.id === course.id ? 'Hide Details' : 'View Details'}
              </button>
              <button onClick={() => onDeleteCourse(course.id)} style={{ backgroundColor: '#dc2626' }}>
                Delete
              </button>
            </div>

            {selectedCourse?.id === course.id && (
              <div style={{ marginTop: '20px', paddingTop: '15px', borderTop: '1px solid var(--border)', fontSize: '0.9rem' }}>
                <h4>Hole Breakdown:</h4>
                <div className="table-responsive">
                  <table>
                    <thead>
                      <tr>
                        <th>Hole</th>
                        <th>Par</th>
                        <th>Tees/Yardages</th>
                      </tr>
                    </thead>
                    <tbody>
                      {course.holes && course.holes.map(h => (
                        <tr key={h.id}>
                          <td><strong>{h.holeNumber}</strong></td>
                          <td>{h.par}</td>
                          <td>
                            {h.yardages && h.yardages.map(y => (
                              <span key={y.id} style={{ marginRight: '8px', padding: '2px 6px', borderRadius: '4px', background: 'var(--bg)', fontSize: '0.8rem' }}>
                                {y.tee.color}: {y.yardage}y
                              </span>
                            ))}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </div>
            )}
          </div>
        ))}
      </div>
    </div>
  );
}

export default CourseList;
EOF

# ==========================================
# 6. GENERATE PLAYER LIST & REGISTRATION (PlayerList.jsx)
# ==========================================

echo "Generating frontend/src/PlayerList.jsx..."
cat << 'EOF' > frontend/src/PlayerList.jsx
import { useState } from 'react';

function PlayerList({ token, players, onAddPlayer }) {
  const [firstName, setFirstName] = useState('');
  const [lastName, setLastName] = useState('');
  const [email, setEmail] = useState('');
  const [handicap, setHandicap] = useState(10.0);

  const handleSubmit = (e) => {
    e.preventDefault();
    const newPlayer = { firstName, lastName, email, handicapIndex: parseFloat(handicap) };

    fetch('/api/rest/players', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      },
      body: JSON.stringify(newPlayer)
    })
    .then(res => {
      if (!res.ok) throw new Error("Player registration failed");
      return res.json();
    })
    .then(savedPlayer => {
      onAddPlayer(savedPlayer);
      setFirstName('');
      setLastName('');
      setEmail('');
      setHandicap(10.0);
      alert("Player registered successfully!");
    })
    .catch(err => alert(err.message));
  };

  return (
    <div style={{ padding: '20px' }}>
      <h2>Handicap Index Registry</h2>

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 2fr', gap: '30px', alignItems: 'start', flexWrap: 'wrap' }}>
        {/* Register Player Form */}
        <form onSubmit={handleSubmit} style={{ background: 'var(--social-bg)', padding: '20px', borderRadius: '8px', border: '1px solid var(--border)' }}>
          <h3>Register Player</h3>
          <div style={{ display: 'flex', flexDirection: 'column', gap: '15px' }}>
            <input type="text" placeholder="First Name" value={firstName} onChange={e => setFirstName(e.target.value)} required />
            <input type="text" placeholder="Last Name" value={lastName} onChange={e => setLastName(e.target.value)} required />
            <input type="email" placeholder="Email" value={email} onChange={e => setEmail(e.target.value)} required />
            <div style={{ display: 'flex', flexDirection: 'column', gap: '5px' }}>
              <label style={{ fontSize: '0.85rem', fontWeight: 'bold' }}>Handicap Index:</label>
              <input type="number" step="0.1" value={handicap} onChange={e => setHandicap(e.target.value)} required />
            </div>
            <button type="submit">Submit Registration</button>
          </div>
        </form>

        {/* Player List View */}
        <div className="table-responsive">
          <table>
            <thead>
              <tr>
                <th>Name</th>
                <th>Email</th>
                <th>Handicap Index</th>
              </tr>
            </thead>
            <tbody>
              {players.map(p => (
                <tr key={p.id}>
                  <td><strong>{p.firstName} {p.lastName}</strong></td>
                  <td>{p.email}</td>
                  <td><span style={{ padding: '4px 8px', borderRadius: '6px', background: 'var(--accent-bg)', color: 'var(--accent)', fontWeight: 'bold' }}>{p.handicapIndex}</span></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}

export default PlayerList;
EOF

# ==========================================
# 7. GENERATE SCORECARD (RoundForm.jsx)
# ==========================================

echo "Generating frontend/src/RoundForm.jsx..."
cat << 'EOF' > frontend/src/RoundForm.jsx
import { useState, useEffect } from 'react';

function RoundForm({ token, players, courses, onAddRound }) {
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
        // Initialize 18 scorecard inputs matching course holes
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

    const roundData = {
      player,
      course,
      teePlayed: tee,
      date
    };

    // Post Round first, then save subsequent scores
    fetch('/api/rest/rounds', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      },
      body: JSON.stringify(roundData)
    })
    .then(res => {
      if (!res.ok) throw new Error("Round configuration failed to register.");
      return res.json();
    })
    .then(savedRound => {
      // Assemble scores nested with the created round
      const scorePromises = scorecardEntries.map(entry => {
        const payload = {
          round: savedRound,
          hole: { id: entry.holeId },
          strokes: parseInt(entry.strokes),
          putts: parseInt(entry.putts),
          fairwayHit: entry.fairwayHit,
          greenInRegulation: calculateGIR(entry.strokes, entry.putts, entry.par)
        };

        return fetch('/api/rest/hole-scores', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${token}`
          },
          body: JSON.stringify(payload)
        }).then(res => res.json());
      });

      return Promise.all(scorePromises).then((finalScores) => {
        savedRound.scores = finalScores;
        onAddRound(savedRound);
        alert("Awesome! Official round and scorecard successfully committed to the database.");
        // Reset scorecard Form
        setSelectedPlayerId('');
        setSelectedCourseId('');
        setSelectedTeeId('');
      });
    })
    .catch(err => alert(err.message));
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
                  <option key={t.id} value={t.id}>{t.color} (Slope: {t.slope})</option>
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
# 8. GENERATE ROOT LAYOUT & SWITCHBOARD (App.jsx)
# ==========================================

echo "Generating frontend/src/App.jsx..."
cat << 'EOF' > frontend/src/App.jsx
import { useEffect, useState } from 'react'
import { Routes, Route } from 'react-router'
import Navbar from './Navbar'
import Home from './Home'
import CourseList from './CourseList'
import PlayerList from './PlayerList'
import RoundForm from './RoundForm'
import './App.css'

function App() {
  const [courses, setCourses] = useState([]);
  const [players, setPlayers] = useState([]);
  const [rounds, setRounds] = useState([]);

  const [username, setUsername] = useState('admin');
  const [password, setPassword] = useState('admin');
  const [token, setToken] = useState(null);
  const [loading, setLoading] = useState(true);

  // 1. SECURITY JWT AUTH HANDSHAKE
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

  // 2. READ GOLF ENTITIES FROM BACKEND (Authenticated)
  useEffect(() => {
    if (!token) {
      setLoading(false);
      return;
    }
    setLoading(true);

    const headers = { 'Authorization': `Bearer ${token}` };

    Promise.all([
      fetch('/api/rest/courses', { headers }).then(res => res.json()),
      fetch('/api/rest/players', { headers }).then(res => res.json()),
      fetch('/api/rest/rounds', { headers }).then(res => res.json())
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
  const handleAddRound = (newRound) => setRounds([...rounds, newRound]);

  const handleDeleteCourse = (id) => {
    if (!window.confirm("Are you sure you want to delete this course layout? This will clear its configuration.")) return;
    fetch(`/api/rest/courses/${id}`, {
      method: 'DELETE',
      headers: { 'Authorization': `Bearer ${token}` }
    }).then(res => {
      if (res.ok) setCourses(courses.filter(c => c.id !== id));
      else alert("Delete permission denied.");
    });
  };

  // --- RENDERING ROUTER & VIEWS SWITCHBOARD ---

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
      <Navbar username={username} onLogout={() => setToken(null)} />
      <Routes>
        <Route path="/" element={<Home courses={courses} players={players} rounds={rounds} />} />
        <Route path="/courses" element={<CourseList token={token} courses={courses} onAddCourse={handleAddCourse} onDeleteCourse={handleDeleteCourse} />} />
        <Route path="/players" element={<PlayerList token={token} players={players} onAddPlayer={handleAddPlayer} />} />
        <Route path="/rounds" element={<RoundForm token={token} players={players} courses={courses} onAddRound={handleAddRound} />} />
      </Routes>
    </div>
  );
}

export default App;
EOF

echo "Done! Full React routing structure is now created inside your frontend folder."