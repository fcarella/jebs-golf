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
  const { token, username, setToken } = useAuth(); // Retrieve username from context

  const [courses, setCourses] = useState([]);
  const [players, setPlayers] = useState([]);
  const [rounds, setRounds] = useState([]);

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