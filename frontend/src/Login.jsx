import { useState } from 'react';

function Login({ onLoginSuccess }) {
  const [isRegistering, setIsRegistering] = useState(false);
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');

  const handleSubmit = async (e) => {
    e.preventDefault();

    if (isRegistering) {
      if (password !== confirmPassword) {
        alert("Passwords do not match!");
        return;
      }

      try {
        const response = await fetch('/api/auth/register', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ username, password })
        });
        const data = await response.json();

        if (data.error) {
          alert(data.error);
        } else {
          alert("Registration successful! You can now log in.");
          setIsRegistering(false);
          setPassword('');
          setConfirmPassword('');
        }
      } catch (err) {
        console.error("Registration connection error:", err);
      }
    } else {
      try {
        const response = await fetch('/api/auth/token', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ username, password })
        });

        if (response.ok) {
          const data = await response.json();
          onLoginSuccess(data.token);
        } else {
          alert("Login failed. Check your credentials.");
        }
      } catch (err) {
        console.error("Login Connection Error:", err);
      }
    }
  };

  return (
    <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', height: '80vh' }}>
      <div className="login-container" style={{ background: 'var(--social-bg)', padding: '35px', borderRadius: '12px', border: '1px solid var(--border)', boxShadow: 'var(--shadow)', width: '100%', maxWidth: '400px' }}>
        <h1 style={{ textAlign: 'center', color: 'var(--accent)', margin: '0 0 10px 0' }}>
          {isRegistering ? '⛳ my.Golf Sign Up' : '⛳ my.Golf Login'}
        </h1>
        <p style={{ textAlign: 'center', fontSize: '0.9rem', marginBottom: '25px' }}>
          {isRegistering ? 'Create your unique golf club account' : 'Verify identity using RSA secured keys'}
        </p>

        <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', gap: '15px' }}>
          <input
            type="text"
            value={username}
            onChange={(e) => setUsername(e.target.value)}
            placeholder="Username"
            required
          />
          <input
            type="password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            placeholder="Password"
            required
          />

          {isRegistering && (
            <input
              type="password"
              value={confirmPassword}
              onChange={(e) => setConfirmPassword(e.target.value)}
              placeholder="Confirm Password"
              required
            />
          )}

          <button type="submit" style={{ padding: '12px' }}>
            {isRegistering ? 'Register Account' : 'Request JWT Token'}
          </button>
        </form>

        <p style={{ textAlign: 'center', marginTop: '20px', fontSize: '0.9rem', margin: '20px 0 0' }}>
          {isRegistering ? 'Already have an account?' : "Don't have an account yet?"}{' '}
          <button
            type="button"
            onClick={() => {
              setIsRegistering(!isRegistering);
              setPassword('');
              setConfirmPassword('');
            }}
            style={{ background: 'none', border: 'none', color: 'var(--accent)', cursor: 'pointer', padding: 0, textDecoration: 'underline', font: 'inherit', fontWeight: 'bold' }}
          >
            {isRegistering ? 'Log In' : 'Sign Up'}
          </button>
        </p>
      </div>
    </div>
  );
}

export default Login;
