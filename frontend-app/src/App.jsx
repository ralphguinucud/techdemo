import React, { useState } from 'react';

function App() {
  const [greeting, setGreeting] = useState(null);
  const [loading, setLoading] = useState(false);

  const handleGreet = async () => {
    setLoading(true);
    try {
      const res = await fetch('/api/greet');
      const data = await res.json();
      setGreeting(data);
    } catch {
      setGreeting({ language: 'Error', message: 'Could not reach backend' });
    }
    setLoading(false);
  };

  return (
    <div style={styles.container}>
      <div style={styles.card}>
        <h1 style={styles.name}>Ralph Jayson</h1>
        <p style={styles.subtitle}>Frontend Store</p>

        <button style={styles.button} onClick={handleGreet} disabled={loading}>
          {loading ? 'Loading...' : 'Greet Me'}
        </button>

        {greeting && (
          <div style={styles.greetingBox}>
            <p style={styles.language}>{greeting.language}</p>
            <p style={styles.message}>{greeting.message}</p>
          </div>
        )}
      </div>
    </div>
  );
}

const styles = {
  container: {
    display: 'flex',
    justifyContent: 'center',
    alignItems: 'center',
    minHeight: '100vh',
    backgroundColor: '#0f172a',
  },
  card: {
    textAlign: 'center',
    padding: '60px 80px',
    borderRadius: '16px',
    backgroundColor: '#1e293b',
    boxShadow: '0 25px 50px rgba(0, 0, 0, 0.4)',
  },
  name: {
    fontSize: '3rem',
    fontWeight: 700,
    color: '#f8fafc',
    margin: '0 0 12px 0',
  },
  subtitle: {
    fontSize: '1.25rem',
    color: '#94a3b8',
    margin: '0 0 30px 0',
    letterSpacing: '2px',
    textTransform: 'uppercase',
  },
  button: {
    padding: '14px 40px',
    fontSize: '1rem',
    fontWeight: 600,
    color: '#0f172a',
    backgroundColor: '#38bdf8',
    border: 'none',
    borderRadius: '8px',
    cursor: 'pointer',
    transition: 'background-color 0.2s',
  },
  greetingBox: {
    marginTop: '24px',
    padding: '20px',
    borderRadius: '8px',
    backgroundColor: '#334155',
  },
  language: {
    fontSize: '0.85rem',
    color: '#38bdf8',
    margin: '0 0 8px 0',
    textTransform: 'uppercase',
    letterSpacing: '1px',
  },
  message: {
    fontSize: '1.5rem',
    color: '#f8fafc',
    margin: 0,
  },
};

export default App;
