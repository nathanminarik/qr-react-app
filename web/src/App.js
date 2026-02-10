import React, { useState } from 'react';
import axios from 'axios';
import WebsiteForm from './components/WebsiteForm';
import ContactForm from './components/ContactForm';
import './App.css';

function App() {
  const [activeTab, setActiveTab] = useState('website');
  const [loading, setLoading] = useState(false);
  const [success, setSuccess] = useState(null);
  const [error, setError] = useState(null);

  const handleWebsiteSubmit = async (formData) => {
    setLoading(true);
    setError(null);
    setSuccess(null);

    try {
      const response = await axios.post(
        'http://localhost:5000/api/qrcode/website',
        formData,
      );
      setSuccess(
        `QR code generated successfully!${response.data.email_sent ? ' Email sent.' : ''}`,
      );
      setTimeout(() => setSuccess(null), 5000);
    } catch (err) {
      setError(err.response?.data?.error || 'Error generating QR code');
    } finally {
      setLoading(false);
    }
  };

  const handleContactSubmit = async (formData) => {
    setLoading(true);
    setError(null);
    setSuccess(null);

    try {
      const response = await axios.post(
        'http://localhost:5000/api/qrcode/contact',
        formData,
      );
      setSuccess(
        `Contact QR code generated successfully!${response.data.email_sent ? ' Email sent.' : ''}`,
      );
      setTimeout(() => setSuccess(null), 5000);
    } catch (err) {
      setError(err.response?.data?.error || 'Error generating contact QR code');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="app">
      <div className="container">
        <header className="header">
          <h1>📱 QR Code Generator</h1>
          <p>
            Generate professional QR codes for websites and contact information
          </p>
        </header>

        <div className="tabs">
          <button
            className={`tab-button ${activeTab === 'website' ? 'active' : ''}`}
            onClick={() => setActiveTab('website')}
          >
            🌐 Website QR Code
          </button>
          <button
            className={`tab-button ${activeTab === 'contact' ? 'active' : ''}`}
            onClick={() => setActiveTab('contact')}
          >
            👤 Contact QR Code
          </button>
        </div>

        {error && <div className="alert alert-error">{error}</div>}
        {success && <div className="alert alert-success">{success}</div>}

        <div className="form-container">
          {activeTab === 'website' ? (
            <WebsiteForm onSubmit={handleWebsiteSubmit} loading={loading} />
          ) : (
            <ContactForm onSubmit={handleContactSubmit} loading={loading} />
          )}
        </div>
      </div>
    </div>
  );
}

export default App;
