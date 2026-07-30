import { Link } from 'react-router';

function Home({ courses, players, rounds }) {
  return (
      <div style={{ padding: '20px' }}>
        <div style={{ textAlign: 'center', padding: '40px 20px', background: 'var(--accent-bg)', borderRadius: '12px', border: '1px solid var(--accent-border)', marginBottom: '30px' }}>
          <h1>my.Golf</h1>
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