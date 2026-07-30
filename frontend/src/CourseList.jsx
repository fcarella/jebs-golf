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
