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
