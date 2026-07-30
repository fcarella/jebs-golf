#!/bin/bash
set -e

echo "Installing axios and react-router in frontend..."
cd frontend
npm install axios react-router
cd ..

echo "Creating api, provider, and route directories..."
mkdir -p frontend/src/api
mkdir -p frontend/src/provider
mkdir -p frontend/src/routes

# ==========================================
# 1. GENERATE GLOBAL AXIOS INTERCEPTOR
# ==========================================
echo "Generating frontend/src/api/axiosConfig.js..."
cat << 'EOF' > frontend/src/api/axiosConfig.js
import axios from 'axios';

const api = axios.create({
    baseURL: '/api' // Map with our Vite Proxy
});

// REQUEST INTERCEPTOR: Automatically attaches JWT Token
api.interceptors.request.use(
    (config) => {
        const token = localStorage.getItem('token');
        if (token) {
            config.headers['Authorization'] = `Bearer ${token}`;
        }
        return config;
    },
    (error) => Promise.reject(error)
);

// RESPONSE INTERCEPTOR: Graceful Expiration Redirects
api.interceptors.response.use(
    (response) => response,
    (error) => {
        if (error.response && (error.response.status === 401 || error.response.status === 403)) {
            localStorage.removeItem('token');
            window.location.href = '/?expired=true';
        }
        return Promise.reject(error);
    }
);

export default api;
EOF

# ==========================================
# 2. GENERATE GLOBAL AUTHENTICATION PROVIDER
# ==========================================
echo "Generating frontend/src/provider/AuthProvider.jsx..."
cat << 'EOF' > frontend/src/provider/AuthProvider.jsx
import { createContext, useContext, useEffect, useMemo, useState } from "react";

const AuthContext = createContext();

export const AuthProvider = ({ children }) => {
    const [token, setToken_] = useState(localStorage.getItem("token"));

    // Decodes the scope claim from base-64 JWT to determine admin status
    const isAdmin = useMemo(() => {
        if (!token) return false;
        try {
            const payload = JSON.parse(window.atob(token.split('.')[1]));
            return payload.scope && payload.scope.includes("ROLE_ADMIN");
        } catch (e) { return false; }
    }, [token]);

    const setToken = (newToken) => {
        setToken_(newToken);
        if (newToken) {
            localStorage.setItem("token", newToken);
        } else {
            localStorage.removeItem("token");
        }
    };

    const contextValue = useMemo(() => ({
        token,
        isAdmin,
        setToken,
        logout: () => setToken(null)
    }), [token, isAdmin]);

    return <AuthContext.Provider value={contextValue}>{children}</AuthContext.Provider>;
};

export const useAuth = () => useContext(AuthContext);
EOF

# ==========================================
# 3. GENERATE ROUTE PROTECTOR GATEKEEPER
# ==========================================
echo "Generating frontend/src/routes/ProtectedRoute.jsx..."
cat << 'EOF' > frontend/src/routes/ProtectedRoute.jsx
import { Navigate, Outlet } from "react-router";
import { useAuth } from "../provider/AuthProvider";

export const ProtectedRoute = () => {
    const { token } = useAuth();

    if (!token) {
        return <Navigate to="/" replace />;
    }

    return <Outlet />;
};
EOF

# ==========================================
# 4. UPDATE ENTRY POINT MAIN.JSX
# ==========================================
echo "Updating frontend/src/main.jsx..."
cat << 'EOF' > frontend/src/main.jsx
import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { BrowserRouter } from 'react-router'
import { AuthProvider } from './provider/AuthProvider'
import './index.css'
import App from './App.jsx'

createRoot(document.getElementById('root')).render(
    <StrictMode>
        <AuthProvider>
            <BrowserRouter>
                <App />
            </BrowserRouter>
        </AuthProvider>
    </StrictMode>,
)
EOF

# ==========================================
# 5. UPDATE NAVIGATION COMPONENT NAVBAR.JSX
# ==========================================
echo "Generating frontend/src/Navbar.jsx..."
cat << 'EOF' > frontend/src/Navbar.jsx
import { Link, useNavigate } from 'react-router';
import { useAuth } from './provider/AuthProvider';

function Navbar({ username }) {
  const { logout, isAdmin } = useAuth();
  const navigate = useNavigate();

  const handleSignOut = () => {
    logout();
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
        <span>👤 <strong>{username}</strong> ({isAdmin ? "Admin" : "User"})</span>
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
# 6. UPDATE DASHBOARD HOME.JSX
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
# 7. UPDATE COURSE LIST WITH BADGES (CourseList.jsx)
# ==========================================
echo "Generating frontend/src/CourseList.jsx with hybrid badge layout..."
cat << 'EOF' > frontend/src/CourseList.jsx
import { useState } from 'react';
import api from './api/axiosConfig';

export const formatTeeColor = (color) => {
  if (!color) return '';
  return color.split('_')
              .map(word => word.charAt(0) + word.slice(1).toLowerCase())
              .join(' / ');
};

export const getTeeBadgeStyle = (color) => {
  const base = {
    padding: '4px 8px',
    borderRadius: '4px',
    fontSize: '0.8rem',
    fontWeight: 'bold',
    marginRight: '6px',
    display: 'inline-block',
    border: '1px solid transparent'
  };
  switch (color) {
    case 'BLACK': return { ...base, backgroundColor: '#111827', color: '#ffffff' };
    case 'GOLD': return { ...base, backgroundColor: '#fbbf24', color: '#111827' };
    case 'GOLD_BLUE': return { ...base, background: 'linear-gradient(135deg, #fbbf24 50%, #3b82f6 50%)', color: '#ffffff' };
    case 'BLUE': return { ...base, backgroundColor: '#3b82f6', color: '#ffffff' };
    case 'BLUE_WHITE': return { ...base, background: 'linear-gradient(135deg, #3b82f6 50%, #ffffff 50%)', color: '#111827', borderColor: '#d1d5db' };
    case 'WHITE': return { ...base, backgroundColor: '#ffffff', color: '#111827', borderColor: '#d1d5db' };
    case 'WHITE_RED': return { ...base, background: 'linear-gradient(135deg, #ffffff 50%, #ef4444 50%)', color: '#111827', borderColor: '#d1d5db' };
    case 'RED': return { ...base, backgroundColor: '#ef4444', color: '#ffffff' };
    case 'ORANGE': return { ...base, backgroundColor: '#f97316', color: '#ffffff' };
    default: return { ...base, backgroundColor: '#9ca3af', color: '#ffffff' };
  }
};

function CourseList({ courses, onAddCourse, onDeleteCourse }) {
  const [showAddForm, setShowAddForm] = useState(false);
  const [name, setName] = useState('');
  const [location, setLocation] = useState('');
  const [selectedCourse, setSelectedCourse] = useState(null);

  const handleSubmit = (e) => {
    e.preventDefault();
    const newCourse = { name, location };

    api.post('/rest/courses', newCourse)
      .then(res => {
        onAddCourse(res.data);
        setName('');
        setLocation('');
        setShowAddForm(false);
        alert("New course added successfully!");
      })
      .catch(err => alert("Unauthorized: Course additions require Admin status."));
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
            <p style={{ marginTop: '10px' }}>
              <strong>Tees Configured:</strong>
            </p>
            <div style={{ display: 'flex', flexWrap: 'wrap', gap: '5px', marginBottom: '15px' }}>
              {course.tees && course.tees.map(t => (
                <span key={t.id} style={getTeeBadgeStyle(t.color)}>
                  {formatTeeColor(t.color)}
                </span>
              ))}
            </div>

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
                              <span key={y.id} style={getTeeBadgeStyle(y.tee.color)}>
                                {formatTeeColor(y.tee.color)}: {y.yardage}y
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
# 8. UPDATE PLAYER LIST (PlayerList.jsx)
# ==========================================
echo "Generating frontend/src/PlayerList.jsx..."
cat << 'EOF' > frontend/src/PlayerList.jsx
import { useState } from 'react';
import api from './api/axiosConfig';

function PlayerList({ players, onAddPlayer }) {
  const [firstName, setFirstName] = useState('');
  const [lastName, setLastName] = useState('');
  const [email, setEmail] = useState('');
  const [handicap, setHandicap] = useState(10.0);

  const handleSubmit = (e) => {
    e.preventDefault();
    const newPlayer = { firstName, lastName, email, handicapIndex: parseFloat(handicap) };

    api.post('/rest/players', newPlayer)
      .then(res => {
        onAddPlayer(res.data);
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
# 9. UPDATE SCORECARD REGISTRATION WITH COMBO TEES (RoundForm.jsx)
# ==========================================
echo "Generating frontend/src/RoundForm.jsx with combo tee options..."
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

    const roundData = {
      player,
      course,
      teePlayed: tee,
      date
    };

    api.post('/rest/rounds', roundData)
    .then(res => {
      const savedRound = res.data;
      const scorePromises = scorecardEntries.map(entry => {
        const payload = {
          round: savedRound,
          hole: { id: entry.holeId },
          strokes: parseInt(entry.strokes),
          putts: parseInt(entry.putts),
          fairwayHit: entry.fairwayHit,
          greenInRegulation: calculateGIR(entry.strokes, entry.putts, entry.par)
        };

        return api.post('/rest/hole-scores', payload).then(res => res.data);
      });

      return Promise.all(scorePromises).then((finalScores) => {
        savedRound.scores = finalScores;
        onAddRound(savedRound);
        alert("Awesome! Official round and scorecard successfully committed to the database.");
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
# 10. GENERATE APP.JSX WIT EXPLICIT AUTH EXPORTS
# ==========================================
echo "Updating frontend/src/App.jsx with Axios configuration logic..."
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

  // 1. HANDSHAKE (No change)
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

  // 2. READ DATA (Authenticated via global axios interceptor)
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
  const handleAddRound = (newRound) => setRounds([...rounds, newRound]);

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

        {/* Secure protected routes */}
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

echo "Upgrade successfully applied!"