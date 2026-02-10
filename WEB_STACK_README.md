# QR Code Generator - Web Stack

This directory contains the web frontend and backend services for the QR Code Generator.

## Architecture

```
┌─────────────────┐
│  React Frontend │ (port 3000)
│  /web           │
└────────┬────────┘
         │
         │ HTTP requests
         │
┌────────▼────────┐
│  Flask API      │ (port 5000)
│  /api           │
└────────┬────────┘
         │
         │ HTTP requests
         │
┌────────▼──────────────────┐
│  Email Microservice        │ (port 5001)
│  /microservices/email-service│
└────────────────────────────┘
```

## Setup & Installation

### Prerequisites

- Node.js 16+ (for React frontend)
- Python 3.7+ (for backend services)
- npm or yarn

### 1. Frontend Setup

```bash
cd web
npm install
npm start
```

The React app will open at `http://localhost:3000`

### Quick local start (minimal)

If you want to run the whole stack locally with the least amount of setup (recommended for development/testing):

1. Copy example env files and edit SMTP credentials (only required if you want email delivery):

```bash
cp .env.example .env
cp microservices/email-service/.env.example microservices/email-service/.env
# Edit microservices/email-service/.env and set SENDER_EMAIL and SENDER_PASSWORD
```

2. Install dependencies and start everything with the helper script:

```bash
make install     # install frontend + backend deps
make env-setup   # create .env files if missing
./start-all.sh   # starts email, api, and frontend
```

3. Open the frontend at `http://localhost:3000` and test QR code generation.

Notes:
- If you do not configure SMTP credentials, QR codes will still be generated locally but email sending will fail (check `/tmp/email-service.log`).
- Alternatively use `docker-compose up --build` after setting `.env` values for an isolated environment.

### 2. API Backend Setup

```bash
cd api
pip install -r requirements.txt
python app.py
```

API will run at `http://localhost:5000`

### 3. Email Microservice Setup

```bash
cd microservices/email-service
pip install -r requirements.txt

# Set environment variables
export SENDER_EMAIL="your-email@gmail.com"
export SENDER_PASSWORD="your-app-password"
export SMTP_SERVER="smtp.gmail.com"
export SMTP_PORT=587

python app.py
```

Email service will run at `http://localhost:5001`

## Configuration

### Email Service

For Gmail:

1. Enable 2-factor authentication on your Gmail account
2. Generate an App Password: https://myaccount.google.com/apppasswords
3. Set environment variables:
   ```bash
   export SENDER_EMAIL="your-email@gmail.com"
   export SENDER_PASSWORD="your-app-password"
   ```

For other email providers, update `SMTP_SERVER` and `SMTP_PORT` accordingly.

## Features

### Frontend (React)

- **Intuitive UI** - Two tabbed forms for website and contact QR codes
- **Website QR Code** - Simple URL input with optional email
- **Contact QR Code** - Complete contact information with vCard support
- **Real-time Validation** - Client-side validation before submission
- **Loading States** - Visual feedback during processing
- **Error Handling** - Clear error messages
- **Email Integration** - Option to email generated QR codes

### Backend API

**Endpoints:**

- `POST /api/qrcode/website` - Generate website QR code

  ```json
  {
    "url": "https://example.com",
    "email": "user@example.com" (optional)
  }
  ```

- `POST /api/qrcode/contact` - Generate contact QR code

  ```json
  {
    "name": "John Doe",
    "phone": "555-123-4567",
    "email": "john@example.com",
    "website": "https://example.com" (optional),
    "send_email": true (optional)
  }
  ```

- `GET /api/qrcode/download/<filename>` - Download QR code image

- `GET /api/health` - Health check

### Email Microservice

**Endpoints:**

- `POST /send-qrcode` - Send QR code via email
  - Expects multipart form data with QR code file
  - Sends personalized emails based on QR type

- `GET /health` - Health check

## File Structure

```
web/
├── package.json          # React dependencies
├── public/
│   └── index.html        # HTML entry point
└── src/
    ├── index.js          # React entry point
    ├── index.css         # Global styles
    ├── App.js            # Main app component
    ├── App.css           # App styles
    └── components/
        ├── WebsiteForm.js     # Website QR form
        ├── ContactForm.js     # Contact QR form
        └── Forms.css          # Form styles

api/
├── requirements.txt      # Python dependencies
├── app.py               # Flask API server
└── uploads/             # Generated QR codes

microservices/email-service/
├── requirements.txt     # Python dependencies
└── app.py              # Email service server
```

## Development

### Frontend Development

```bash
cd web
npm start          # Start dev server with hot reload
npm build          # Build for production
npm test           # Run tests
```

### Backend Development

```bash
cd api
python app.py      # Run with debug mode

# Or with environment variables
export FLASK_ENV=development
export FLASK_DEBUG=1
python app.py
```

### Testing

Frontend:

```bash
cd web
npm test
```

Backend:

```bash
cd api
pytest test_app.py
```

## API Examples

### Generate Website QR Code

```bash
curl -X POST http://localhost:5000/api/qrcode/website \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://www.example.com",
    "email": "user@example.com"
  }'
```

### Generate Contact QR Code

```bash
curl -X POST http://localhost:5000/api/qrcode/contact \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Alice Johnson",
    "phone": "555-123-4567",
    "email": "alice@example.com",
    "website": "https://www.example.com",
    "send_email": true
  }'
```

## Deployment

### Frontend (React)

```bash
cd web
npm build
# Deploy the `build/` folder to:
# - Vercel, Netlify, GitHub Pages
# - S3 + CloudFront
# - Docker container
```

### Backend (Flask)

```bash
# Production server (gunicorn)
pip install gunicorn
gunicorn -w 4 -b 0.0.0.0:5000 app:app

# Or using Docker
docker build -t qrcode-api .
docker run -p 5000:5000 qrcode-api
```

### Email Microservice

```bash
# Production server (gunicorn)
pip install gunicorn
gunicorn -w 2 -b 0.0.0.0:5001 app:app
```

## Troubleshooting

### CORS Issues

If frontend can't reach API:

- Ensure API is running on port 5000
- Check that `CORS(app)` is enabled in `api/app.py`
- Verify firewall settings

### Email Not Sending

- Check environment variables are set correctly
- Verify SMTP credentials
- Check email service is running on port 5001
- Review application logs for errors

### QR Code Not Generating

- Ensure main `generator.py` is in parent directory
- Check `uploads/` directory has write permissions
- Verify API is running and health check passes

## Future Enhancements

- [ ] Batch QR code generation
- [ ] QR code customization (colors, logos)
- [ ] Download history/analytics
- [ ] User authentication
- [ ] Admin dashboard
- [ ] API rate limiting
- [ ] Database integration
- [ ] Mobile app version

## License

Same as parent project

## Support

For issues or questions, check the main [README.md](../README.md) or open an issue on GitHub.
