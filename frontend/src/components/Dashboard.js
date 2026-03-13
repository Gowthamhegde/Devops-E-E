import React from 'react';

const Dashboard = ({ user, onLogout }) => {
  return (
    <div className="container">
      <div className="dashboard">
        <div className="header">
          <h1>Dashboard</h1>
          <button className="btn" onClick={onLogout} style={{ width: 'auto' }}>
            Logout
          </button>
        </div>
        
        <div>
          <h2>Welcome, {user.name}!</h2>
          <p><strong>Email:</strong> {user.email}</p>
          <p><strong>User ID:</strong> {user.id}</p>
          <p><strong>Member since:</strong> {new Date(user.createdAt).toLocaleDateString()}</p>
        </div>

        <div style={{ marginTop: '30px' }}>
          <h3>Application Status</h3>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: '20px', marginTop: '20px' }}>
            <div style={{ padding: '20px', background: '#e8f5e8', borderRadius: '8px' }}>
              <h4>Frontend</h4>
              <p>✅ React App Running</p>
            </div>
            <div style={{ padding: '20px', background: '#e8f5e8', borderRadius: '8px' }}>
              <h4>Backend</h4>
              <p>✅ API Connected</p>
            </div>
            <div style={{ padding: '20px', background: '#e8f5e8', borderRadius: '8px' }}>
              <h4>Database</h4>
              <p>✅ PostgreSQL Connected</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default Dashboard;