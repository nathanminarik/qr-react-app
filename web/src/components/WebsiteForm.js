import React, { useState } from 'react';
import './Forms.css';

function WebsiteForm({ onSubmit, loading }) {
  const [formData, setFormData] = useState({
    url: '',
    email: '',
  });

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData((prev) => ({
      ...prev,
      [name]: value,
    }));
  };

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!formData.url.trim()) {
      alert('Please enter a URL');
      return;
    }
    onSubmit(formData);
    setFormData({ url: '', email: '' });
  };

  return (
    <form onSubmit={handleSubmit} className="form">
      <div className="form-group">
        <label htmlFor="url">Website URL *</label>
        <input
          type="url"
          id="url"
          name="url"
          value={formData.url}
          onChange={handleChange}
          placeholder="https://www.example.com"
          required
          disabled={loading}
        />
        <small>The URL your QR code will link to</small>
      </div>

      <div className="form-group">
        <label htmlFor="email">Email (optional)</label>
        <input
          type="email"
          id="email"
          name="email"
          value={formData.email}
          onChange={handleChange}
          placeholder="your-email@example.com"
          disabled={loading}
        />
        <small>Send the QR code to this email address</small>
      </div>

      <button type="submit" className="submit-button" disabled={loading}>
        {loading ? 'Generating...' : 'Generate QR Code'}
      </button>
    </form>
  );
}

export default WebsiteForm;
