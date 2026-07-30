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
