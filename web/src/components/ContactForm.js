import React, { useState } from 'react';
import './Forms.css';

function ContactForm({ onSubmit, loading }) {
  const [formData, setFormData] = useState({
    name: '',
    phone: '',
    email: '',
    website: '',
    send_email: false,
  });

  const handleChange = (e) => {
    const { name, value, type, checked } = e.target;
    setFormData((prev) => ({
      ...prev,
      [name]: type === 'checkbox' ? checked : value,
    }));
  };

  const handleSubmit = (e) => {
    e.preventDefault();

    // Validate required fields
    if (
      !formData.name.trim() ||
      !formData.phone.trim() ||
      !formData.email.trim()
    ) {
      alert('Please fill in all required fields');
      return;
    }

    onSubmit(formData);
    setFormData({
      name: '',
      phone: '',
      email: '',
      website: '',
      send_email: false,
    });
  };

  return (
    <form onSubmit={handleSubmit} className="form">
      <div className="form-group">
        <label htmlFor="name">Full Name *</label>
        <input
          type="text"
          id="name"
          name="name"
          value={formData.name}
          onChange={handleChange}
          placeholder="John Doe"
          required
          disabled={loading}
        />
      </div>

      <div className="form-group">
        <label htmlFor="phone">Phone Number *</label>
        <input
          type="tel"
          id="phone"
          name="phone"
          value={formData.phone}
          onChange={handleChange}
          placeholder="555-123-4567"
          required
          disabled={loading}
        />
      </div>

      <div className="form-group">
        <label htmlFor="email">Email Address *</label>
        <input
          type="email"
          id="email"
          name="email"
          value={formData.email}
          onChange={handleChange}
          placeholder="john@example.com"
          required
          disabled={loading}
        />
      </div>

      <div className="form-group">
        <label htmlFor="website">Website (optional)</label>
        <input
          type="url"
          id="website"
          name="website"
          value={formData.website}
          onChange={handleChange}
          placeholder="https://www.example.com"
          disabled={loading}
        />
      </div>

      <div className="form-group checkbox">
        <input
          type="checkbox"
          id="send_email"
          name="send_email"
          checked={formData.send_email}
          onChange={handleChange}
          disabled={loading}
        />
        <label htmlFor="send_email">Send QR code to email</label>
      </div>

      <button type="submit" className="submit-button" disabled={loading}>
        {loading ? 'Generating...' : 'Generate Contact QR Code'}
      </button>
    </form>
  );
}

export default ContactForm;
