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
